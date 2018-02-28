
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
                        AxisYTitle = "(" + Lang.txtPlaceInAgentCnt + ")",
                        AxisXTitle = "(" + Lang.txtTeamMember + ")",
                        TotalMargin = new System.Windows.Thickness(0, 48, 0, 0),
                        ChartHeight = 400,
                        ChartWidth = 600,
                        HorizontalBar = false,
                        IsShowLegend = false,
                        // ConstantLineValue = 98,
                        ConstantLineText = Lang.txtAvg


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
                        //  ChartWidth = 600,
                        // ChartHeight = 450,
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
                List<GetMD_AgentDataAnalysis_V2_Manage_AccountStructureResult> _list = new List<GetMD_AgentDataAnalysis_V2_Manage_AccountStructureResult>();
                if (_u.msg == "OK" && _u.wLst != null) {
                    foreach (var item in _u.wLst.ToList()) {
                        var clone = (GetMD_AgentDataAnalysis_V2_Manage_AccountStructureResult)RollsMary.Share.Utils.CloneObject(item);
                        _list.Add(clone);
                    }
                    ManageAccountLst = _list.ToList();
                    LoadBarCharList(ManageAccountLst);
                    List<string> _defLst = new List<string>();
                    _defLst.Add("0");
                    LoadPieCharList(_defLst);


                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        public void LoadBarCharList(List<GetMD_AgentDataAnalysis_V2_Manage_AccountStructureResult> pList) {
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
                    wGroupType = MDChartGroupType.MemberSpread.ToString(),


                });
            }

            UcChartXYBarAccountStructureVM.BarDataList = ChartDbUtil.GetXYBarDataList(_rtn, MDChartGroupType.MemberSpread);
            UcChartXYBarAccountStructureVM.HorizontalBar = false;
            UcChartXYBarAccountStructureVM.ConstantLineValue = (_TotalAgentCnt / _TotaTeamCnt);
            UcChartXYBarAccountStructureVM.ConstantLineText = Lang.txtAvg + "(" + UcChartXYBarAccountStructureVM.ConstantLineValue.ToString() + ")";



        }

        public void LoadPieCharList(List<string> pUsrId) {
            List<GetMD_AgentDataAnalysisV2Result> _rtn = new List<GetMD_AgentDataAnalysisV2Result>();
            decimal _TotalCnt = 0;
            List<GetMD_AgentDataAnalysis_V2_Manage_AccountStructureResult> _list = new List<GetMD_AgentDataAnalysis_V2_Manage_AccountStructureResult>();
            _list = ManageAccountLst.Where(x => pUsrId.Contains(x.wSecondGroupCode) || pUsrId.FirstOrDefault() == "0").ToList();

            PieChartList = new List<GetMD_AgentDataAnalysisV2Result>();
            _TotalCnt = _list.Sum(x => x.wGroupAgentCnt) ?? 0;

            var wFirstGroupCodeLst = _list.Select(x => x.wFirstGroupCode).Distinct();


            foreach (var item in wFirstGroupCodeLst) {
                if (item != "NOGROUP") {
                    decimal _AgentCnt = Convert.ToInt32(_list.Where(x => x.wFirstGroupCode == item).Sum(x => x.wGroupAgentCnt) ?? 0);
                    decimal _percent = _AgentCnt > 0 && _TotalCnt > 0 ? (_AgentCnt / _TotalCnt) * 100 : 0;
                    _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                        wGroupType = "MemberSpread",
                        wGroupCode = _list.Where(x => x.wFirstGroupCode == item).FirstOrDefault().wSecondGroupCode,
                        wGroupName = _list.Where(x => x.wFirstGroupCode == item).FirstOrDefault().wFirstGroupName,
                        wGroupAgentCnt = Convert.ToInt32(_AgentCnt),
                        wGroupPercent = _percent

                    });
                }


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
            if (_message.wGroupTypeCode != null && _message.wGroupTypeCode.Contains(MDChartGroupType.MemberSpread.ToString())) {
                List<string> _lst = new List<string>();
                _lst.Add(_message.wGroupTypeCode.Replace("_" + MDChartGroupType.MemberSpread.ToString(), ""));
                LoadPieCharList(_lst);
            }
        }



    }
}

