using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Marketing.Helpers;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst.Marketing;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Marketing.ViewModel {

    public class TeamAnalysisViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            if (_UcChartXYBarTeamVM != null) {
                _UcChartXYBarTeamVM.Cleanup();
            }
            if (_UcChartXYBarTeamMembersVM != null) {
                _UcChartXYBarTeamMembersVM.Cleanup();
            }

            if (_UcChartPieLocationVM != null) {
                _UcChartPieLocationVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TeamAnalysisViewModel>(TypeKey);
        }

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    //日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Date,
                        pVisibility = true,
                        pSeq = 2,
                        pDateIsShowYearMth = true,
                        pDate_YearMthText = Lang.wVouYearMth,
                        pParentPanel = ParentPanel.NormalPanel,
                    });

                    _spvm.UcDateVM.wYearMth = LoginInfo.wYearMth;
                }
                return _spvm;
            }
        }

        private List<GetMD_AgentLocationDataAnalysisDtlResult> __MD_AgentLocationDataAnalysisDtlList;
        public List<GetMD_AgentLocationDataAnalysisDtlResult> MD_AgentLocationDataAnalysisDtlList {
            get { return __MD_AgentLocationDataAnalysisDtlList; }
            set { Set(() => MD_AgentLocationDataAnalysisDtlList, ref __MD_AgentLocationDataAnalysisDtlList, value); }
        }

        private UcChartXYStackedVerticalViewModel _UcChartXYBarTeamVM;
        public UcChartXYStackedVerticalViewModel UcChartXYBarTeamVM {
            get {
                if (_UcChartXYBarTeamVM == null) {
                    _UcChartXYBarTeamVM = new UcChartXYStackedVerticalViewModel() {
                        ChartTitle = Lang.txtMDChartTeam,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsTeamColor,
                        AxisXTitle = null,
                        TotalMargin = new System.Windows.Thickness(0, 48, 0, 0)
                    };
                }
                return _UcChartXYBarTeamVM;
            }
        }

        private UcChartXYStackedVerticalViewModel _UcChartXYBarTeamMembersVM;
        public UcChartXYStackedVerticalViewModel UcChartXYBarTeamMembersVM {
            get {
                if (_UcChartXYBarTeamMembersVM == null) {
                    _UcChartXYBarTeamMembersVM = new UcChartXYStackedVerticalViewModel() {
                        ChartTitle = Lang.txtMDChartTeamMembers,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsTeamColor,
                        AxisXTitle = null,
                        ChartHeight = 430,
                        ChartWidth = 1720,
                        TotalMargin = new System.Windows.Thickness(0, 48, 0, 0)
                    };
                }
                return _UcChartXYBarTeamMembersVM;
            }
        }

        private UcChartPieViewModel _UcChartPieLocationVM;
        public UcChartPieViewModel UcChartPieLocationVM {
            get {
                if (_UcChartPieLocationVM == null) {
                    _UcChartPieLocationVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtLocation,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsLocationColor,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieLocationVM;
            }
        }

        private IMarketingRepository __repository;

        public TeamAnalysisViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TEAMANALYSIS;
            ModuleTitle = Lang.typeTeamAnalysis_Core;
            TitleName = Lang.typeTeamAnalysis_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_SearchCommand() {
            LoadData();

            base.Run_SearchCommand();
        }

        private void LoadData() {

            LoadChartDataFromDb(MDChartTeamAnalsyisGroupType.Team);
            LoadChartDataFromDb(MDChartTeamAnalsyisGroupType.Location);
            LoadChartDataFromDb(MDChartTeamAnalsyisGroupType.TeamMember);
        }

        private async void LoadChartDataFromDb(MDChartTeamAnalsyisGroupType pGroupType) {
            try {
                IsBusy = true;
                if (pGroupType == MDChartTeamAnalsyisGroupType.TeamMember) {

                    GetMD_AgentLocationDataAnalysisDtlRt _rt = new GetMD_AgentLocationDataAnalysisDtlRt() {
                        pYearMth = (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "",
                    };

                    GetMD_AgentLocationDataAnalysisDtlRp _rp = await __repository.GetMD_AgentLocationDataAnalysisDtl(_rt);

                    if (_rp.msg == "OK") {
                        if (_rp.wRecordCount > 0) {
                            LoadCharXYBarData(new List<GetMD_AgentLocationDataAnalysisDtlResult>(_rp.wLst), pGroupType);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                } else {
                    GetMD_AgentLocationDataAnalysisRt _rt = new GetMD_AgentLocationDataAnalysisRt() {
                        pGroupType = pGroupType.ToString(),
                        pYearMth = (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "",
                    };

                    GetMD_AgentLocationDataAnalysisRp _rp = await __repository.GetMD_AgentLocationDataAnalysis(_rt);

                    if (_rp.msg == "OK") {
                        if (_rp.wRecordCount > 0) {
                            LoadCharXYBarData(new List<GetMD_AgentLocationDataAnalysisResult>(_rp.wLst), pGroupType);
                            LoadChartPieData(new List<GetMD_AgentLocationDataAnalysisResult>(_rp.wLst), pGroupType);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private UcChartPieViewModel _UcChartPieAccountMainStructureVM;
        public UcChartPieViewModel UcChartPieAccountMainStructureVM {
            get {
                if (_UcChartPieAccountMainStructureVM == null) {
                    _UcChartPieAccountMainStructureVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtAccountMainStructure,
                        ColorOptList = MDChartAccountStructureColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieAccountMainStructureVM;
            }
        }

        private void LoadChartPieData<T>(T pDataList, MDChartTeamAnalsyisGroupType pGroupType) {
            if (pGroupType == MDChartTeamAnalsyisGroupType.Location) {
                List<GetMD_AgentLocationDataAnalysisResult> _dataList = new List<GetMD_AgentLocationDataAnalysisResult>();
                if (pDataList is List<GetMD_AgentLocationDataAnalysisResult>)
                    _dataList = pDataList as List<GetMD_AgentLocationDataAnalysisResult>;
                UcChartPieLocationVM.PieDataList = ChartDbUtil.GetChartPieDataList(_dataList);
            }
        }

        private void LoadCharXYBarData<T>(T pDataList, MDChartTeamAnalsyisGroupType pGroupType) {
            if (pGroupType == MDChartTeamAnalsyisGroupType.Team) {
                List<GetMD_AgentLocationDataAnalysisResult> _dataList = new List<GetMD_AgentLocationDataAnalysisResult>();
                if (pDataList is List<GetMD_AgentLocationDataAnalysisResult>)
                    _dataList = pDataList as List<GetMD_AgentLocationDataAnalysisResult>;
                UcChartXYBarTeamVM.BarDataList = ChartDbUtil.GetXYBarDataList(_dataList);
            } else if (pGroupType == MDChartTeamAnalsyisGroupType.TeamMember) {
                List<GetMD_AgentLocationDataAnalysisDtlResult> _dataList = new List<GetMD_AgentLocationDataAnalysisDtlResult>();
                if (pDataList is List<GetMD_AgentLocationDataAnalysisDtlResult>)
                    _dataList = pDataList as List<GetMD_AgentLocationDataAnalysisDtlResult>;
                UcChartXYBarTeamMembersVM.BarDataList = ChartDbUtil.GetXYBarDataList(_dataList);
            }
        }
    }
}