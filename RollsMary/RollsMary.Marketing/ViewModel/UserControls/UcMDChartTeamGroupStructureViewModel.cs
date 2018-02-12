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
    public class UcMDChartTeamGroupStructureViewModel : ViewModelBase {


        public override void Cleanup() {

            if (_UcChartXYTeamAgentVM != null) {
                _UcChartXYTeamAgentVM.Cleanup();
            }

            if (_UcChartXYTeamPlayerVM != null) {
                _UcChartXYTeamPlayerVM.Cleanup();
            }

            if (_UcChartPieVM != null) {
                _UcChartPieVM.Cleanup();
            }


            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartTeamGroupStructureViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);

            base.Cleanup();
        }

        private MarketingRepository __repository = new MarketingRepository();

        private GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRt __request;

        private bool __VisPlayBar = false;
        public bool VisPlayBar {
            get { return __VisPlayBar; }
            set { Set(() => VisPlayBar, ref __VisPlayBar, value); }
        }

        private bool __VisPie = false;
        public bool VisPie {
            get { return __VisPie; }
            set { Set(() => VisPie, ref __VisPie, value); }
        }

        private bool __IsPieBusy = false;
        public bool IsPieBusy {
            get { return __IsPieBusy; }
            set { Set(() => IsPieBusy, ref __IsPieBusy, value); }
        }

        private long _SelectedTeamID = 0;
        public long SelectedTeamID {
            get { return _SelectedTeamID; }
            set {
                Set(() => SelectedTeamID, ref _SelectedTeamID, value);
            }
        }

        private bool __VisAgentBar = false;
        public bool VisAgentBar {
            get { return __VisAgentBar; }
            set { Set(() => VisAgentBar, ref __VisAgentBar, value); }
        }

        private string __Type;
        public string Type {
            get { return __Type; }
            set { Set(() => Type, ref __Type, value); }
        }

        private long __TeamRID;
        public long TeamRID {
            get { return __TeamRID; }
            set { Set(() => TeamRID, ref __TeamRID, value); }
        }

        private List<GetMD_AgentDataAnalysis_V2_Manage_TeamGroupResult> __resultList;
        public List<GetMD_AgentDataAnalysis_V2_Manage_TeamGroupResult> ResultList {
            get { return __resultList; }
            set { Set(() => ResultList, ref __resultList, value); }
        }

        private UcChartXYStackedBarV2ViewModel _UcChartXYTeamPlayerVM;
        public UcChartXYStackedBarV2ViewModel UcChartXYTeamPlayerVM {
            get {
                if (_UcChartXYTeamPlayerVM == null) {
                    List<Share.Models.Option> _color = new List<Share.Models.Option>();
                    _color.Add(new Share.Models.Option {
                        Key = "1",
                        Title = "#ac9f7c",
                        Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#ac9f7c"))
                    });

                    _UcChartXYTeamPlayerVM = new UcChartXYStackedBarV2ViewModel() {
                        ChartTitle = Lang.txtTeamPlayerDistribute,
                        ColorOptList = _color,
                        ChartWidth = 500,
                        ChartHeight = 400,
                        AxisXTitle = "(" + Lang.txtTeamMember + ")",
                        AxisYTitle = "(" + Lang.txtTeam + ")",
                        TotalMargin = new System.Windows.Thickness(0, 48, 0, 0),
                        isShowConstantLine = true,
                        ConstantLineText = Lang.txtAvg,
                        HorizontalBar = false
                    };
                }
                return _UcChartXYTeamPlayerVM;
            }
            set { Set(() => UcChartXYTeamPlayerVM, ref _UcChartXYTeamPlayerVM, value); }
        }

        private UcChartXYStackedBarV2ViewModel _UcChartXYTeamAgentVM;
        public UcChartXYStackedBarV2ViewModel UcChartXYTeamAgentVM {
            get {

                List<Share.Models.Option> _color = new List<Share.Models.Option>();
                _color.Add(new Share.Models.Option {
                    Key = "1",
                    Title = "#857ac8",
                    Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#857ac8"))
                });
                if (_UcChartXYTeamAgentVM == null) {
                    _UcChartXYTeamAgentVM = new UcChartXYStackedBarV2ViewModel() {
                        ChartTitle = Lang.txtTeamAgentDistribute,
                        ColorOptList = _color,
                        ChartWidth = 550,
                        ChartHeight = 400,
                        AxisXTitle = "(" + Lang.txtTeamMember + ")",
                        AxisYTitle = "(" + Lang.txtTeam + ")",
                        TotalMargin = new System.Windows.Thickness(0, 48, 0, 0),
                        isShowConstantLine = true,
                        ConstantLineText = Lang.txtAvg,
                        HorizontalBar = false
                    };
                }
                return _UcChartXYTeamAgentVM;
            }
            set {
                Set(() => UcChartXYTeamAgentVM, ref _UcChartXYTeamAgentVM, value);
            }
        }

        private UcChartPieViewModel _UcChartPieVM;
        public UcChartPieViewModel UcChartPieVM {
            get {
                if (_UcChartPieVM == null) {
                    _UcChartPieVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtAgentChange,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsLocationColor,
                        // ChartWidth = 600,
                        //ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieVM;
            }
        }

        private List<GetMD_AgentDataAnalysisV2Result> __PieChartList;
        public List<GetMD_AgentDataAnalysisV2Result> PieChartList {
            get { return __PieChartList; }
            set { Set(() => PieChartList, ref __PieChartList, value); }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDTEAMSTRUCTURE;
            LoadRegisterData();
            base.Set_ViewModel();
        }

        public void SetRequest(long pUsrRid, string pYearMth, string pLineGrp, string pRole, string pType) {
            __request = new GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRt() {
                pUsrRid = pUsrRid,
                pYearMonth = pYearMth,
                pLineGrp = pLineGrp,
                pRole = pRole
            };


            this.Type = pType;
            switch (Type) {

                case "":
                    VisAgentBar = true;
                    VisPlayBar = true;
                    VisPie = false;
                    break;
                case "Play":
                    VisAgentBar = false;
                    VisPlayBar = true;
                    VisPie = true;
                    break;
                case "Agent":
                    VisAgentBar = true;
                    VisPlayBar = false;
                    VisPie = true;
                    break;
            }
        }

        public async void LoadData() {

            LoadTeamGroup();
            if (VisPie) LoadPieCharList();
        }

        private async void LoadTeamGroup() {
            if (__request == null)
                return;
            try {
                IsBusy = true;
                GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRp _u = await __repository.GetMD_AgentDataAnalysis_V2_Manage_TeamGroupAsync(__request);

                if (_u.msg == "OK" && _u.wLst != null) {
                    ResultList = _u.wLst.Where(m => m.wFirstGroupCode == TeamRID.ToString() || TeamRID == 0).ToList();
                    LoadBarChartData();

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadBarChartData() {
            if (ResultList != null) {
                var agentList = new List<Share.Models.Chart.ChartXYBarModel>();
                var playerList = new List<Share.Models.Chart.ChartXYBarModel>();



                foreach (var item in ResultList) {
                    if (item.wGroupType == "AgentGroup") {
                        agentList.Add(new Share.Models.Chart.ChartXYBarModel() {
                            wArgumentDesc = item.wFirstGroupName,
                            wBarValue = item.wGroupAgentCnt ?? 0,
                            wGroupTypeCode = item.wFirstGroupCode + "_" + MDChartGroupType.TeamStructure.ToString(),
                            wBarDesc = item.wGroupAgentCnt?.ToString(),


                        });
                    } else {
                        playerList.Add(new Share.Models.Chart.ChartXYBarModel() {
                            wArgumentDesc = item.wFirstGroupName,
                            wBarValue = item.wGroupAgentCnt ?? 0,
                            wGroupTypeCode = item.wFirstGroupCode + "_" + MDChartGroupType.TeamStructure.ToString(),
                            wBarDesc = item.wGroupAgentCnt?.ToString(),

                        });
                    }
                }


                if (agentList.Count > 0) {
                    UcChartXYTeamAgentVM.BarDataList = agentList;
                    UcChartXYTeamAgentVM.ConstantLineValue = Convert.ToInt32(agentList.Select(x => x.wBarValue).Average());
                }

                if (playerList.Count > 0) {
                    UcChartXYTeamPlayerVM.BarDataList = playerList;
                    UcChartXYTeamPlayerVM.ConstantLineValue = Convert.ToInt32(playerList.Select(x => x.wBarValue).Average());
                }

            }
        }


        private async void LoadPieCharList() {
            List<GetMD_AgentDataAnalysisV2Result> _rtn = new List<GetMD_AgentDataAnalysisV2Result>();
            int _TotalCnt = 0;
            IsPieBusy = true;
            string _agentList = string.Empty;
            int _agentCnt = 0;
            try {

                GetMD_AgentDataAnalysis_V2_Manage_AgentChangeRp _u = await __repository.GetMD_AgentDataAnalysis_V2_Manage_AgentChangeAsync(new GetMD_AgentDataAnalysis_V2Rt {
                    pUsrRid = __request.pUsrRid,
                    pLineGrp = __request.pLineGrp,
                    pRole = __request.pRole,
                    pTeamRID = TeamRID,
                    pYearMonth = __request.pYearMonth

                });
                PieChartList = new List<GetMD_AgentDataAnalysisV2Result>();

                if (_u.msg == "OK" && _u.wLst != null) {
                    var _tmpLst = _u.wLst.Where(m => m.wSecondGroupCode == TeamRID.ToString() || TeamRID == 0);

                    _TotalCnt = _tmpLst.Sum(x => x.wGroupAgentCnt) ?? 0;

                    foreach (var item in _tmpLst.ToList().Where(x => x.wGroupType == (this.Type == "Agent" ? "AgentGroup" : "PlayerGroup"))) {


                        _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                            wGroupType = "AgentChange",
                            wGroupCode = item.wSecondGroupCode,
                            wGroupName = item.wFirstGroupName,
                            //wGroupAmtHKD = wTtlRealOutStanding_NOOD,
                            wGroupAgentCnt = item.wGroupAgentCnt,
                            wGroupPercent = _TotalCnt > 0 ? (item.wGroupAgentCnt ?? 0) / _TotalCnt : 0,
                            wGroupAgentList = item.wGroupAgentList

                        });

                    }

                    //All AgentGroup data with team and type
                    PieChartList = new List<GetMD_AgentDataAnalysisV2Result>(_rtn);


                    //Sum up AgentCnt By FirstGroupCode(type)
                    _rtn = new List<GetMD_AgentDataAnalysisV2Result>();
                    _tmpLst.ToList().Where(x => x.wGroupType == (this.Type == "Agent" ? "AgentGroup" : "PlayerGroup")).Select(x => new { x.wFirstGroupCode, x.wFirstGroupName }).Distinct().ToList().ForEach(x => {
                        //Since AgentCnt will be duplicated by teams, so correct agent cnt should be distinct  by agent list
                        _agentList = _tmpLst.ToList().Where(q => q.wGroupType == (this.Type == "Agent" ? "AgentGroup" : "PlayerGroup") && q.wFirstGroupCode == x.wFirstGroupCode).Select(q => q.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                        _agentCnt = _agentList.Split(',').Distinct().Count();
                        _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                        //Group by FirstGroupCode(type)
                        _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                            wGroupType = "AgentChange",
                            wGroupCode = x.wFirstGroupCode,
                            wGroupName = x.wFirstGroupName,
                            wGroupAgentCnt = _agentCnt,
                            wGroupAgentList = _agentList
                        });
                    });

                    List<ChartPieModel> _DataList = ChartDbUtil.GetChartPieDataList(_rtn, MDChartGroupType.AgentChange, MDChartGroupPercentBy.GroupAgentCnt, true);
                    UcChartPieVM.PieDataList = _DataList;

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsPieBusy = false;
            }

        }

        private void FilterPieChart(string pUsrId) {

            List<ChartPieModel> _DataList = ChartDbUtil.GetChartPieDataList(PieChartList.Where(x => x.wGroupCode == pUsrId).ToList(),
                MDChartGroupType.AgentChange, MDChartGroupPercentBy.GroupAgentCnt, true);
            UcChartPieVM.PieDataList = _DataList;

        }

        private void LoadRegisterData() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private void OnCreatePageFromChart(ChartDisplayModelMessage _message) {
            try {

                if (_message.wGroupTypeCode != null && Type != null && _message.wGroupTypeCode.Contains(MDChartGroupType.TeamStructure.ToString())) {

                    string[] _SelectedTeamID = _message.wGroupTypeCode.Split('_');

                    if (Type != "")
                        FilterPieChart(_SelectedTeamID[0]);
                    else {

                        SelectedTeamID = Convert.ToInt64(_SelectedTeamID[0]);

                        RaisePropertyChanged("SelectedTeamID");

                    }


                }
            } catch (Exception ex) {


            }


        }

    }
}
