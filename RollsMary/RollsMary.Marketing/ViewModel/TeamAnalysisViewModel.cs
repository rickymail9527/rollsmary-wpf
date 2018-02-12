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
using System.Linq;

namespace RollsMary.Marketing.ViewModel {

    public class TeamAnalysisViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            if (_UcChartXYBarTeamVM != null) {
                _UcChartXYBarTeamVM.Cleanup();
            }
            if (UcChartXYBarTeamMembersVMList != null && UcChartXYBarTeamMembersVMList.Count > 0) {
                UcChartXYBarTeamMembersVMList.ForEach(s => s.Cleanup());
            }

            if (_UcChartPieLocationVM != null) {
                _UcChartPieLocationVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TeamAnalysisViewModel>(TypeKey);
        }

        private List<GetMD_AgentSpecialIdentityDataAnalysisResult> __GetMD_AgentSpecialIdentityDataAnalysisList;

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

        private List<UcChartXYStackedVerticalViewModel> __MD_AgentLocationDataAnalysisDtlList;
        public List<UcChartXYStackedVerticalViewModel> MD_AgentLocationDataAnalysisDtlList {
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

        private UcChartXYStackedVerticalViewModel _UcChartXYBarSpecialIdentityVM;
        public UcChartXYStackedVerticalViewModel UcChartXYBarSpecialIdentityVM {
            get {
                return _UcChartXYBarSpecialIdentityVM;
            }
            set {
                Set(() => UcChartXYBarSpecialIdentityVM, ref _UcChartXYBarSpecialIdentityVM, value);
            }
        }

        private List<UcChartXYStackedVerticalViewModel> _UcChartXYBarTeamMembersVMList;
        public List<UcChartXYStackedVerticalViewModel> UcChartXYBarTeamMembersVMList {
            get {
                return _UcChartXYBarTeamMembersVMList;
            }
            set {
                Set(() => UcChartXYBarTeamMembersVMList, ref _UcChartXYBarTeamMembersVMList, value);
            }
        }

        private UcChartPieViewModel _UcChartPieLocationVM;
        public UcChartPieViewModel UcChartPieLocationVM {
            get {
                if (_UcChartPieLocationVM == null) {
                    _UcChartPieLocationVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtLocation,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsLocationColor,
                        // ChartWidth = 430,
                        // ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieLocationVM;
            }
        }

        private bool _isTeamBusy = false;
        public bool IsTeamBusy {
            get { return _isTeamBusy; }
            set { Set(() => IsTeamBusy, ref _isTeamBusy, value); }
        }

        private bool _isLocationBusy = false;
        public bool IsLocationBusy {
            get { return _isLocationBusy; }
            set { Set(() => IsLocationBusy, ref _isLocationBusy, value); }
        }

        private bool _isTeamMembersBusy = false;
        public bool IsTeamMembersBusy {
            get { return _isTeamMembersBusy; }
            set { Set(() => IsTeamMembersBusy, ref _isTeamMembersBusy, value); }
        }

        private bool _IsSpecialIdentityBusy = false;
        public bool IsSpecialIdentityBusy {
            get { return _IsSpecialIdentityBusy; }
            set { Set(() => IsSpecialIdentityBusy, ref _IsSpecialIdentityBusy, value); }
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
            LoadChartDataFromDb(MDChartTeamAnalsyisGroupType.TeamMember);
            LoadChartDataFromDb(MDChartTeamAnalsyisGroupType.Team);
            LoadChartDataFromDb(MDChartTeamAnalsyisGroupType.Location);
            LoadChartDataFromDb(MDChartTeamAnalsyisGroupType.SpecialIdentity);
        }

        private async void LoadChartDataFromDb(MDChartTeamAnalsyisGroupType pGroupType) {
            try {
                switch (pGroupType) {
                    case MDChartTeamAnalsyisGroupType.Team:
                        IsTeamBusy = true;
                        break;
                    case MDChartTeamAnalsyisGroupType.Location:
                        IsLocationBusy = true;
                        break;
                    case MDChartTeamAnalsyisGroupType.TeamMember:
                        IsTeamMembersBusy = true;
                        break;
                    case MDChartTeamAnalsyisGroupType.SpecialIdentity:
                        IsSpecialIdentityBusy = true;
                        break;
                };

                if (pGroupType == MDChartTeamAnalsyisGroupType.TeamMember) {

                    GetMD_AgentLocationDataAnalysisDtlRt _rt = new GetMD_AgentLocationDataAnalysisDtlRt() {
                        pYearMth = (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "",
                    };

                    GetMD_AgentLocationDataAnalysisDtlRp _rp = await __repository.GetMD_AgentLocationDataAnalysisDtl(_rt);

                    if (_rp.msg == "OK") {
                        LoadCharXYBarData(new List<GetMD_AgentLocationDataAnalysisDtlResult>(_rp.wLst), pGroupType);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                }
                if (pGroupType == MDChartTeamAnalsyisGroupType.SpecialIdentity) {

                    GetMD_AgentSpecialIdentityDataAnalysisRp _rp = await __repository.GetMD_AgentSpecialIdentityDataAnalysisAsync();

                    if (_rp.msg == "OK") {
                        LoadCharXYBarData(new List<GetMD_AgentSpecialIdentityDataAnalysisResult>(_rp.wLst), pGroupType);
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
                        LoadCharXYBarData(new List<GetMD_AgentLocationDataAnalysisResult>(_rp.wLst), pGroupType);
                        LoadChartPieData(new List<GetMD_AgentLocationDataAnalysisResult>(_rp.wLst), pGroupType);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                switch (pGroupType) {
                    case MDChartTeamAnalsyisGroupType.Team:
                        IsTeamBusy = false;
                        break;
                    case MDChartTeamAnalsyisGroupType.Location:
                        IsLocationBusy = false;
                        break;
                    case MDChartTeamAnalsyisGroupType.TeamMember:
                        IsTeamMembersBusy = false;
                        break;
                    case MDChartTeamAnalsyisGroupType.SpecialIdentity:
                        IsSpecialIdentityBusy = false;
                        break;
                };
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
                UcChartPieLocationVM.PieDataList = ChartDbUtil.GetChartPieDataList(_dataList, pIsNotDataLoadDefaultData: true);
            }
        }

        private void LoadCharXYBarData<T>(T pDataList, MDChartTeamAnalsyisGroupType pGroupType) {
            if (pGroupType == MDChartTeamAnalsyisGroupType.Team) {
                List<GetMD_AgentLocationDataAnalysisResult> _dataList = new List<GetMD_AgentLocationDataAnalysisResult>();
                if (pDataList is List<GetMD_AgentLocationDataAnalysisResult>)
                    _dataList = pDataList as List<GetMD_AgentLocationDataAnalysisResult>;
                UcChartXYBarTeamVM.BarDataList = ChartDbUtil.GetXYBarDataList(_dataList);
            } else if (pGroupType == MDChartTeamAnalsyisGroupType.SpecialIdentity) {
                List<GetMD_AgentSpecialIdentityDataAnalysisResult> _dataList = new List<GetMD_AgentSpecialIdentityDataAnalysisResult>();
                if (pDataList is List<GetMD_AgentSpecialIdentityDataAnalysisResult>)
                    _dataList = pDataList as List<GetMD_AgentSpecialIdentityDataAnalysisResult>;

                UcChartXYBarSpecialIdentityVM = new UcChartXYStackedVerticalViewModel() {
                    ChartTitle = Lang.txtMDChartSpecialIdentity,
                    ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsSpecialIdentityColor,
                    AxisXTitle = null,
                    ChartHeight = 430,
                    ChartWidth = 1720,
                    TotalMargin = new System.Windows.Thickness(0, 48, 0, 0)
                };
                UcChartXYBarSpecialIdentityVM.BarDataList = ChartDbUtil.GetXYBarDataList(_dataList);
            } else if (pGroupType == MDChartTeamAnalsyisGroupType.TeamMember) {
                List<GetMD_AgentLocationDataAnalysisDtlResult> _dataList = new List<GetMD_AgentLocationDataAnalysisDtlResult>();
                List<UcChartXYStackedVerticalViewModel> _teamMembersVMList = new List<UcChartXYStackedVerticalViewModel>();
                if (pDataList is List<GetMD_AgentLocationDataAnalysisDtlResult>) {
                    _dataList = pDataList as List<GetMD_AgentLocationDataAnalysisDtlResult>;
                    List<string> _locationList = _dataList.Select(s => s.wGroupType).Distinct().ToList();
                    foreach (string _location in _locationList) {
                        string _locationName = SysInfo.mLookup.Where(s => s.wType == "COUNTRY" && s.wCode == _location).Select(s => s.wTitle).FirstOrDefault();
                        UcChartXYStackedVerticalViewModel _ucChartXYBarTeamMembersVM = new UcChartXYStackedVerticalViewModel() {
                            ChartTitle = Lang.txtMDChartTeamMembers + "(" + _locationName + ")",
                            ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsColor,
                            AxisXTitle = null,
                            ChartHeight = 430,
                            ChartWidth = 1720,
                            TotalMargin = new System.Windows.Thickness(0, 48, 0, 0),
                        };
                        _ucChartXYBarTeamMembersVM.BarDataList = ChartDbUtil.GetXYBarDataList(_dataList.Where(s => s.wGroupType == _location).ToList());
                        _teamMembersVMList.Add(_ucChartXYBarTeamMembersVM);
                    }
                }
                UcChartXYBarTeamMembersVMList = _teamMembersVMList;
            }
        }

        //private List<Share.Models.Option> GetBarSpecialIdentityColor(List<GetMD_AgentSpecialIdentityDataAnalysisResult> _dataList) {
        //    List<Share.Models.Option> _Lst = new List<Share.Models.Option>();
        //    int _idx = 1;

        //    foreach (var _item in _dataList) {
        //        _Lst.Add(new Share.Models.Option() { Key = _idx.ToString(), Title = _item.wBackGroundColorA, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom(_item.wBackGroundColorA)), wDescr = _item.wBackGroundColorA });

        //        _idx++;
        //    }

        //    return _Lst;
        //}
    }
}
