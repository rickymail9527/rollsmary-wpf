using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.Model.Messages;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.CRMDashboard;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Base.ViewModel.UserControls.CRMDashboard;
using RollsMary.Marketing.Data;
using RollsMary.Marketing.Helpers;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst.Marketing;
using RollsMary.Share.Models;
using RollsMary.Share.Models.Chart;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class AccountDataAnalysisViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.Cleanup();
            }

            if (_UcMDChartTopInfoVM != null) {
                _UcMDChartTopInfoVM.PropertyChanged -= UcMDChartTopInfoVM_PropertyChanged;
                _UcMDChartTopInfoVM.Cleanup();
            }

            #region 業績 Cleanup
            if (_UcChartPieAreaVM != null) {
                _UcChartPieAreaVM.Cleanup();
            }

            if (_UcChartPieProductVM != null) {
                _UcChartPieProductVM.Cleanup();
            }

            if (_UcChartPieRollingCashVM != null) {
                _UcChartPieRollingCashVM.Cleanup();
            }

            if (_UcChartXYBarForeignTourVM != null) {
                _UcChartXYBarForeignTourVM.Cleanup();
            }

            if (_UcChartPieAreaMacauProductVM != null) {
                _UcChartPieAreaMacauProductVM.Cleanup();
            }

            if (_UcChartPieAreaManilaProductVM != null) {
                _UcChartPieAreaManilaProductVM.Cleanup();
            }

            if (_UcChartPieAreaForeignVM != null) {
                _UcChartPieAreaForeignVM.Cleanup();
            }

            if (_UcChartPieAreaForeignProductVM != null) {
                _UcChartPieAreaForeignProductVM.Cleanup();
            }

            #endregion

            #region 入場 Cleanup
            if (_UcChartPieAreaCurYearMthPlaceInVM != null) {
                _UcChartPieAreaCurYearMthPlaceInVM.Cleanup();
            }
            if (_UcChartPieAreaCreditPlaceInVM != null) {
                _UcChartPieAreaCreditPlaceInVM.Cleanup();
            }

            if (_UcChartPieAreaCashAndMarkerPlaceInVM != null) {
                _UcChartPieAreaCashAndMarkerPlaceInVM.Cleanup();
            }

            if (_UcChartPieAreaTripTypePlaceInVM != null) {
                _UcChartPieAreaTripTypePlaceInVM.Cleanup();
            }

            if (_UcChartPieAreaPlaceInGiftVM != null) {
                _UcChartPieAreaPlaceInGiftVM.Cleanup();
            }

            if (_UcChartPieAreaPlaceInRecordVM != null) {
                _UcChartPieAreaPlaceInRecordVM.Cleanup();
            }


            #endregion

            #region 接觸 Cleanup
            if (_UcChartPieAreaContactAgentCntVM != null) {
                _UcChartPieAreaContactAgentCntVM.Cleanup();
            }

            if (_UcChartPieAreaContactTypeAgentCntVM != null) {
                _UcChartPieAreaContactTypeAgentCntVM.Cleanup();
            }

            if (_UcChartXYBarContactTypeCntVM != null) {
                _UcChartXYBarContactTypeCntVM.Cleanup();
            }

            if (_UcChartXYBarAgentComplaintCntVM != null) {
                _UcChartXYBarAgentComplaintCntVM.Cleanup();
            }
            #endregion

            #region 借貸 Cleanup
            if (_UcChartPieAreaCreditVM != null) {
                _UcChartPieAreaCreditVM.Cleanup();
            }
            if (_UcChartPieAreaOverdueVM != null) {
                _UcChartPieAreaOverdueVM.Cleanup();
            }

            if (_UcChartPieAreaDayPassVM != null) {
                _UcChartPieAreaDayPassVM.Cleanup();
            }

            if (_UcChartPieAreaRollingRatioVM != null) {
                _UcChartPieAreaRollingRatioVM.Cleanup();
            }

            if (_UcChartXYBarNewCreditAgentCntVM != null) {
                _UcChartXYBarNewCreditAgentCntVM.Cleanup();
            }
            #endregion

            #region "排名 Cleanup"
            if (_UcChartXYRollingBarVM != null) {
                _UcChartXYRollingBarVM.Cleanup();
            }
            if (_UcChartXYWinBarVM != null) {
                _UcChartXYWinBarVM.Cleanup();
            }
            if (_UcChartXYLossBarVM != null) {
                _UcChartXYLossBarVM.Cleanup();
            }
            if (_UcChartXYBarDemandAndComplaintVM != null) {
                _UcChartXYBarDemandAndComplaintVM.Cleanup();
            }
            #endregion

            #region "Tracking Cleanup"

            if (_UCMDAgentListVM != null) {
                _UCMDAgentListVM.Cleanup();
            }
            if (_UCMDNewAssignListVM != null) {
                _UCMDNewAssignListVM.Cleanup();
            }

            if (_UCMDTransferListVM != null) {
                _UCMDTransferListVM.Cleanup();
            }

            if (_UCMDAgentTripListVM != null) {
                _UCMDAgentTripListVM.Cleanup();
            }

            #endregion "Tracking Cleanup"


            if (_UcTeamMemberListVM != null) {
                _UcTeamMemberListVM.Cleanup();
            }

            #region 戶口結構 Cleanup
            if (_UcChartPieAccountMainStructureVM != null) {
                _UcChartPieAccountMainStructureVM.Cleanup();
            }

            if (_UcChartPieAccountMainStructure_SummaryVM != null) {
                _UcChartPieAccountMainStructure_SummaryVM.Cleanup();
            }

            if (_UcChartPieAllAccountVM != null) {
                _UcChartPieAllAccountVM.Cleanup();
            }

            if (_UcChartPieAllCountHeadVM != null) {
                _UcChartPieAllCountHeadVM.Cleanup();
            }

            if (_UcChartPieAllAgentVM != null) {
                _UcChartPieAllAgentVM.Cleanup();
            }

            if (_UcChartPieAllGamblersVM != null) {
                _UcChartPieAllGamblersVM.Cleanup();
            }

            if (_UcChartPieAllCreditAccountVM != null) {
                _UcChartPieAllCreditAccountVM.Cleanup();
            }

            if (_UcChartPieAgentCreditVM != null) {
                _UcChartPieAgentCreditVM.Cleanup();
            }

            if (_UcChartPieGamblersCreditVM != null) {
                _UcChartPieGamblersCreditVM.Cleanup();
            }
            #endregion

            if (_UCMDAgentTripListVM != null) {
                _UCMDAgentTripListVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AccountDataAnalysisViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        #region "private properties"
        private MDChartGroupPercentBy __piePercentBy = MDChartGroupPercentBy.GroupAgentCnt;
        private MDChartAccountStructureCount __accountStructureType = MDChartAccountStructureCount.AGENT;
        private IMarketingRepository __repository;
        #endregion "private properties"

        public AccountDataAnalysisViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
        }
        #region "getter and setter"
        private bool __IsAchieveBusy;
        public bool IsAchieveBusy {
            get { return __IsAchieveBusy; }
            set { Set(() => IsAchieveBusy, ref __IsAchieveBusy, value); }
        }


        private bool __IsCheckInBusy;
        public bool IsCheckInBusy {
            get { return __IsCheckInBusy; }
            set { Set(() => IsCheckInBusy, ref __IsCheckInBusy, value); }
        }

        private bool __IsContectBusy;
        public bool IsContectBusy {
            get { return __IsContectBusy; }
            set { Set(() => IsContectBusy, ref __IsContectBusy, value); }
        }

        private bool __IsMarkerBusy;
        public bool IsMarkerBusy {
            get { return __IsMarkerBusy; }
            set { Set(() => IsMarkerBusy, ref __IsMarkerBusy, value); }
        }

        private bool __IsRollingRankBusy;
        public bool IsRollingRankBusy {
            get { return __IsRollingRankBusy; }
            set { Set(() => IsRollingRankBusy, ref __IsRollingRankBusy, value); }
        }

        private bool __IsWinLossRankBusy;
        public bool IsWinLossRankBusy {
            get { return __IsWinLossRankBusy; }
            set { Set(() => IsWinLossRankBusy, ref __IsWinLossRankBusy, value); }
        }

        private bool __IsAccountStructureBusy;
        public bool IsAccountStructureBusy {
            get { return __IsAccountStructureBusy; }
            set { Set(() => IsAccountStructureBusy, ref __IsAccountStructureBusy, value); }
        }

        private bool __IsLeader = false;
        public bool IsLeader {
            get { return __IsLeader; }
            set { Set(() => IsLeader, ref __IsLeader, value); }
        }



        private int __scrollToTop = -1;
        public int ScrollToPosition {
            get { return __scrollToTop; }
            set {
                Set(() => ScrollToPosition, ref __scrollToTop, value);
            }
        }

        private MDAccountDataAnalysicPageType __MDMainViewType = MDAccountDataAnalysicPageType.MainChart;

        public MDAccountDataAnalysicPageType MDMainViewType {
            get { return __MDMainViewType; }
            set {
                Set(() => MDMainViewType, ref __MDMainViewType, value);
                UpdateMainViewVis();
            }
        }

        private Visibility _VisMainChart = Visibility.Visible;
        public Visibility VisMainChart {
            get { return _VisMainChart; }
            set { Set(() => VisMainChart, ref _VisMainChart, value); }
        }

        private Visibility _VisTracking = Visibility.Collapsed;
        public Visibility VisTracking {
            get { return _VisTracking; }
            set { Set(() => VisTracking, ref _VisTracking, value); }
        }

        private Visibility __VisNewAssignLst = Visibility.Collapsed;
        public Visibility VisNewAssignLst {
            get { return __VisNewAssignLst; }
            set { Set(() => VisNewAssignLst, ref __VisNewAssignLst, value); }
        }

        private Visibility __VisTeamDetailLst = Visibility.Collapsed;
        public Visibility VisTeamDetailLst {
            get { return __VisTeamDetailLst; }
            set { Set(() => VisTeamDetailLst, ref __VisTeamDetailLst, value); }
        }

        private Visibility __VisTransferLst = Visibility.Collapsed;
        public Visibility VisTransferLst {
            get { return __VisTransferLst; }
            set { Set(() => VisTransferLst, ref __VisTransferLst, value); }
        }

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    Task.Run(async () => { await GetTeamList(); }).Wait();
                    Task.Run(async () => { await LoadTeamMemberList(); }).Wait();

                    if (TeamList != null && TeamList.Count() > 0)
                        IsLeader = TeamList.Where(s => s.wYearMth == LoginInfo.wYearMth).Select(s => s.wRole).FirstOrDefault() != "MEMBER";

                    //UserId(臨時僅用于特別用戶Demo)
                    if (LoginInfo.wUserRid == 1000001124 || LoginInfo.wUserRid == 10000000019732) {
                        _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                            pControl = SearchControl.Text1,
                            pVisibility = false,
                            pSeq = 1,
                            pText_Text = Lang.global_txtUserID + "(臨時，僅用于Demo)",
                            pParentPanel = ParentPanel.NormalPanel,
                        });
                    }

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

                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.CheckBox1,
                        pVisibility = false,
                        pSeq = 3,
                        pCheckBox_Text = "用Demo數據(臨時，僅用于Demo)",
                        pParentPanel = ParentPanel.NormalPanel,
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList1,
                        pSeq = 4,
                        pVisibility = IsLeader,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = new List<Option>(),
                        pUcList_ItemListName = Lang.global_txtTeam,
                        pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList2,
                        pSeq = 5,
                        pVisibility = IsLeader,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = MemberList,
                        pUcList_ItemListName = Lang.global_txtTeamMember,
                        pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });

                    _spvm.UcDateVM.PropertyChanged += UcDateVM_PropertyChanged;
                    _spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;

                    filterTeamListByYearMonth();

                    // _spvm.UcDateVM.wIsEnabled = false;
                    // InitControl();
                }
                return _spvm;
            }
        }

        private void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SelectedItem" && _spvm.UcList1VM.SelectedValue == "") {
                _spvm.UcList1VM.SelectedValue = "0";
            }

            if (e.PropertyName == "SelectedItem") {
                long _teamRid = 0;
                if (_spvm.UcList1VM != null && _spvm.UcList1VM.ItemList.Count() > 0 && !string.IsNullOrEmpty(_spvm.UcList1VM.Key))
                    _teamRid = long.Parse(_spvm.UcList1VM.Key ?? "0");
                Task.Run(async () => { await LoadTeamMemberList(_teamRid); }).Wait();
                _spvm.UcList2VM.ItemList = MemberList;
                _spvm.UcList2VM.SelectedValue = (LoginInfo.wUserRid ?? 0).ToString();
            }
        }

        private void UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wYear" || e.PropertyName == "wMonth") {
                filterTeamListByYearMonth();
            }
        }

        private void filterTeamListByYearMonth() {
            if (_spvm.UcList1VM != null && TeamList != null) {
                List<Option> _lst = new List<Option>();

                foreach (GetTeamListByUsrIdResult _result in TeamList) {

                    if (
                            (_spvm.UcDateVM.wYearMth == LoginInfo.wYearMth && _result.wYearMth == "")
                            ||
                            _spvm.UcDateVM.wYearMth == _result.wYearMth
                        ) {
                        _lst.Add(new Option() { Title = _result.wName, Key = _result.wTeamRID.ToString(), wDescr = _result.wRole });
                    }
                }

                if (_lst.Count() <= 0)
                    _lst.Add(new Option { Title = string.Empty, Key = "0", wDescr = string.Empty });

                _spvm.UcList1VM.ItemList = _lst;
            }
        }

        private List<Option> _TypeOptionLst = Share.Global.OptionLst.MDChartSelectTypeLst.Options;
        public List<Option> TypeOptionLst {

            get {
                return _TypeOptionLst;
            }
            set { Set(() => TypeOptionLst, ref _TypeOptionLst, value); }
        }

        private MDTopAccountModel _topAccountData;
        public MDTopAccountModel TopAccountData {
            get { return _topAccountData; }
            set {
                Set(() => TopAccountData, ref _topAccountData, value);

            }
        }

        private UcMDChartTopInfoViewModel _UcMDChartTopInfoVM;
        public UcMDChartTopInfoViewModel UcMDChartTopInfoVM {
            get {
                if (_UcMDChartTopInfoVM == null) {
                    _UcMDChartTopInfoVM = new UcMDChartTopInfoViewModel() { };
                    _UcMDChartTopInfoVM.PropertyChanged += UcMDChartTopInfoVM_PropertyChanged;
                }
                return _UcMDChartTopInfoVM;
            }
        }

        private UcTeamMemberListViewModel _UcTeamMemberListVM;
        public UcTeamMemberListViewModel UcTeamMemberListVM {
            get {
                if (_UcTeamMemberListVM == null) {
                    _UcTeamMemberListVM = new UcTeamMemberListViewModel() { };
                    //_UcTeamMemberListViewModel.PropertyChanged += UcMDChartTopInfoVM_PropertyChanged;
                }
                return _UcTeamMemberListVM;
            }
        }


        /*業績 Line1 
       *  1.1 地區分佈   Pie
          1.2 產品分佈  Pie
          1.3 現金及借貸業績比例  Pie
          1.4 海外團出團次數 Bar
       */
        #region "業績 Line1 "
        //1.1 地區分佈   Pie"
        private UcChartPieViewModel _UcChartPieAreaVM;
        public UcChartPieViewModel UcChartPieAreaVM {
            get {
                if (_UcChartPieAreaVM == null) {
                    _UcChartPieAreaVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_Area,
                        ColorOptList = MDChartAchieveColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise

                    };

                }
                return _UcChartPieAreaVM;

            }
        }

        //1.2 產品分佈  Pie
        private UcChartPieViewModel _UcChartPieProductVM;
        public UcChartPieViewModel UcChartPieProductVM {
            get {
                if (_UcChartPieProductVM == null) {
                    _UcChartPieProductVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_Product,
                        ColorOptList = MDChartAchieveColorOptLst.OptionsColor,
                        ChartResolveOverlappingMode = DevExpress.Xpf.Charts.ResolveOverlappingMode.JustifyAllAroundPoint
                    };
                }
                return _UcChartPieProductVM;
            }
        }

        //1.3 現金及借貸業績比例  Pie
        private UcChartPieViewModel _UcChartPieRollingCashVM;
        public UcChartPieViewModel UcChartPieRollingCashVM {
            get {
                if (_UcChartPieRollingCashVM == null) {
                    _UcChartPieRollingCashVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_RollingCash,
                        ColorOptList = MDChartAchieveColorOptLst.OptionsColor2,
                        ChartResolveOverlappingMode = DevExpress.Xpf.Charts.ResolveOverlappingMode.HideOverlapped
                    };
                }
                return _UcChartPieRollingCashVM;
            }
        }



        //1.4 海外團出團次數 Bar
        private UcChartXYBarViewModel _UcChartXYBarForeignTourVM;
        public UcChartXYBarViewModel UcChartXYBarForeignTourVM {
            get {
                if (_UcChartXYBarForeignTourVM == null) {
                    _UcChartXYBarForeignTourVM = new UcChartXYBarViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_ForeignTourCnt
                    };
                }
                return _UcChartXYBarForeignTourVM;
            }
        }
        #endregion "業績 Line1 "

        /*
          業績Line2
            2.1 澳門產品分佈 pie   AreaMacauProduct
            2.2 馬尼拉產品分佈 pie   AreaManilaProduct
            2.3 海外廳轉碼分佈 pie   AreaForeign
            2.4 海外廳產品分佈   pie  AreaForeignProduct
         */
        #region "業績Line2"
        //2.1 澳門產品分佈 pie
        private UcChartPieViewModel _UcChartPieAreaMacauProductVM;
        public UcChartPieViewModel UcChartPieAreaMacauProductVM {
            get {
                if (_UcChartPieAreaMacauProductVM == null) {
                    _UcChartPieAreaMacauProductVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_AreaMacauProduct,
                        ColorOptList = MDChartAchieveColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaMacauProductVM;

            }
        }

        //2.2 馬尼拉產品分佈 pie
        private UcChartPieViewModel _UcChartPieAreaManilaProductVM;
        public UcChartPieViewModel UcChartPieAreaManilaProductVM {
            get {
                if (_UcChartPieAreaManilaProductVM == null) {

                    _UcChartPieAreaManilaProductVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_AreaManilaProduct,
                        ColorOptList = MDChartAchieveColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaManilaProductVM;

            }
        }

        //2.3 海外廳轉碼分佈 pie 
        private UcChartPieViewModel _UcChartPieAreaForeignVM;
        public UcChartPieViewModel UcChartPieAreaForeignVM {
            get {
                if (_UcChartPieAreaForeignVM == null) {
                    _UcChartPieAreaForeignVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_AreaForeign,
                        ColorOptList = MDChartAchieveColorOptLst.OptionsColor3,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaForeignVM;

            }
        }
        //2.4 海外廳產品分佈
        private UcChartPieViewModel _UcChartPieAreaForeignProductVM;
        public UcChartPieViewModel UcChartPieAreaForeignProductVM {
            get {
                if (_UcChartPieAreaForeignProductVM == null) {
                    _UcChartPieAreaForeignProductVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_AreaForeignProduct,
                        ColorOptList = MDChartAchieveColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaForeignProductVM;

            }
        }
        #endregion "業績Line2"

        #region 入場

        /// <summary>
        /// 本月入場
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaCurYearMthPlaceInVM;
        public UcChartPieViewModel UcChartPieAreaCurYearMthPlaceInVM {
            get {
                if (_UcChartPieAreaCurYearMthPlaceInVM == null) {
                    _UcChartPieAreaCurYearMthPlaceInVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMthCheckIn,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ColorOptList = MDChartPlaceInColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaCurYearMthPlaceInVM;

            }
            set { Set(() => UcChartPieAreaCurYearMthPlaceInVM, ref _UcChartPieAreaCurYearMthPlaceInVM, value); }
        }

        /// <summary>
        /// 批額入場
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaCreditPlaceInVM;
        public UcChartPieViewModel UcChartPieAreaCreditPlaceInVM {
            get {
                if (_UcChartPieAreaCreditPlaceInVM == null) {
                    _UcChartPieAreaCreditPlaceInVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.RollSourceType_CREDIT + Lang.txtCheckIn,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ColorOptList = MDChartPlaceInColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaCreditPlaceInVM;

            }
            set { Set(() => UcChartPieAreaCreditPlaceInVM, ref _UcChartPieAreaCreditPlaceInVM, value); }
        }
        /// <summary>
        /// 現金及借貸入場
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaCashAndMarkerPlaceInVM;
        public UcChartPieViewModel UcChartPieAreaCashAndMarkerPlaceInVM {
            get {
                if (_UcChartPieAreaCashAndMarkerPlaceInVM == null) {
                    _UcChartPieAreaCashAndMarkerPlaceInVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_CashAndMarkerPlaceIn,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ColorOptList = MDChartPlaceInColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaCashAndMarkerPlaceInVM;

            }
            set { Set(() => UcChartPieAreaCashAndMarkerPlaceInVM, ref _UcChartPieAreaCashAndMarkerPlaceInVM, value); }
        }

        /// <summary>
        /// 類別
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaTripTypePlaceInVM;
        public UcChartPieViewModel UcChartPieAreaTripTypePlaceInVM {
            get {
                if (_UcChartPieAreaTripTypePlaceInVM == null) {
                    _UcChartPieAreaTripTypePlaceInVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.global_txtType,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ColorOptList = MDChartPlaceInColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaTripTypePlaceInVM;

            }
            set { Set(() => UcChartPieAreaTripTypePlaceInVM, ref _UcChartPieAreaTripTypePlaceInVM, value); }
        }

        /// <summary>
        /// 入場禮遇
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaPlaceInGiftVM;
        public UcChartPieViewModel UcChartPieAreaPlaceInGiftVM {
            get {
                if (_UcChartPieAreaPlaceInGiftVM == null) {
                    _UcChartPieAreaPlaceInGiftVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtCheckIn + Lang.txtCOMP,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ColorOptList = MDChartPlaceInColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaPlaceInGiftVM;

            }
            set { Set(() => UcChartPieAreaPlaceInGiftVM, ref _UcChartPieAreaPlaceInGiftVM, value); }
        }
        /// <summary>
        /// 入場記錄
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaPlaceInRecordVM;
        public UcChartPieViewModel UcChartPieAreaPlaceInRecordVM {
            get {
                if (_UcChartPieAreaPlaceInRecordVM == null) {
                    _UcChartPieAreaPlaceInRecordVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.typeENTER_LEAVE_GAME_RECORD_Core,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ColorOptList = MDChartPlaceInColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaPlaceInRecordVM;

            }
        }

        #endregion

        #region 接觸
        /// <summary>
        /// 接觸-> 本月戶口接觸
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaContactAgentCntVM;
        public UcChartPieViewModel UcChartPieAreaContactAgentCntVM {
            get {
                if (_UcChartPieAreaContactAgentCntVM == null) {
                    _UcChartPieAreaContactAgentCntVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_CurrMthAgentMeetUp,
                        ColorOptList = MDChartContactColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaContactAgentCntVM;

            }
        }

        /// <summary>
        ///  接觸-> 本月接觸類型
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaContactTypeAgentCntVM;
        public UcChartPieViewModel UcChartPieAreaContactTypeAgentCntVM {
            get {
                if (_UcChartPieAreaContactTypeAgentCntVM == null) {
                    _UcChartPieAreaContactTypeAgentCntVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_ContactTypeAgentCnt,
                        ColorOptList = MDChartContactColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaContactTypeAgentCntVM;

            }
        }

        /// <summary>
        ///  接觸-> 累計約見/需求/投訴
        /// </summary>
        private UcChartXYStackedBarViewModel _UcChartXYBarContactTypeCntVM;
        public UcChartXYStackedBarViewModel UcChartXYBarContactTypeCntVM {
            get {
                if (_UcChartXYBarContactTypeCntVM == null) {
                    _UcChartXYBarContactTypeCntVM = new UcChartXYStackedBarViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_ContactTypeCnt,
                        ColorOptList = MDChartContactColorOptLst.OptionsContactTypeColor,
                        AxisXTitle = null,
                        TotalMargin = new System.Windows.Thickness(0, 48, 0, 0)

                    };

                }
                return _UcChartXYBarContactTypeCntVM;

            }
        }

        /// <summary>
        ///  接觸-> 需求及投訴個案
        /// </summary>
        private UcChartXYStackedBarViewModel _UcChartXYBarAgentComplaintCntVM;
        public UcChartXYStackedBarViewModel UcChartXYBarAgentComplaintCntVM {
            get {
                if (_UcChartXYBarAgentComplaintCntVM == null) {
                    _UcChartXYBarAgentComplaintCntVM = new UcChartXYStackedBarViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_AgentComplaintCnt,
                        ColorOptList = MDChartContactColorOptLst.OptionsComplaintColor

                    };

                }
                return _UcChartXYBarAgentComplaintCntVM;
            }
        }
        #endregion

        #region 借貸

        /// <summary>
        /// 批額戶口
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaCreditVM;
        public UcChartPieViewModel UcChartPieAreaCreditVM {
            get {
                if (_UcChartPieAreaCreditVM == null) {
                    _UcChartPieAreaCreditVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtCreditAccount,
                        ColorOptList = MDChartMarkerColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaCreditVM;

            }
        }

        /// <summary>
        /// 過期額
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaOverdueVM;
        public UcChartPieViewModel UcChartPieAreaOverdueVM {
            get {
                if (_UcChartPieAreaOverdueVM == null) {
                    _UcChartPieAreaOverdueVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.global_txtTtlExpireOutstanding + Lang.global_txtAmt,
                        ColorOptList = MDChartMarkerColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaOverdueVM;

            }
        }

        /// <summary>
        /// 最長過期天數
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaDayPassVM;
        public UcChartPieViewModel UcChartPieAreaDayPassVM {
            get {
                if (_UcChartPieAreaDayPassVM == null) {
                    _UcChartPieAreaDayPassVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtCRMMaxOverdueDay,
                        ColorOptList = MDChartMarkerColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaDayPassVM;

            }
        }

        /// <summary>
        /// 本月批額轉碼倍數
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaRollingRatioVM;
        public UcChartPieViewModel UcChartPieAreaRollingRatioVM {
            get {
                if (_UcChartPieAreaRollingRatioVM == null) {
                    _UcChartPieAreaRollingRatioVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtCurrentMonth + Lang.txtCashType_Credit + Lang.txtForeignExtraRollTime,
                        ColorOptList = MDChartMarkerColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaRollingRatioVM;

            }
        }

        /// <summary>
        /// 新增批額戶口
        /// </summary>
        private UcChartXYStackedBarViewModel _UcChartXYBarNewCreditAgentCntVM;
        public UcChartXYStackedBarViewModel UcChartXYBarNewCreditAgentCntVM {
            get {
                if (_UcChartXYBarNewCreditAgentCntVM == null) {
                    _UcChartXYBarNewCreditAgentCntVM = new UcChartXYStackedBarViewModel() {
                        ChartTitle = Lang.action_INSERT_type + Lang.txtCreditAccount,
                        AxisYTitle = "(" + Lang.txtPlaceInAgentCnt + ")"

                    };
                }
                return _UcChartXYBarNewCreditAgentCntVM;
            }
        }

        #endregion

        #region "排名"
        //Rolling轉碼排行 

        private UcChartXYRankBarViewModel _UcChartXYRollingBarVM;
        public UcChartXYRankBarViewModel UcChartXYRollingBarVM {
            get {
                if (_UcChartXYRollingBarVM == null) {
                    _UcChartXYRollingBarVM = new UcChartXYRankBarViewModel() {
                        ChartWidth = 930,
                        ColorOptList = MDChartRollingColorOptLst.OptionsColorFilter_Rolling,
                        IsUseBarColorizer = true,
                        RangeMultipleValue = 10,
                        BarDataList = null,
                        ChartTitle = "轉碼排行"

                    };
                }
                return _UcChartXYRollingBarVM;
            }
        }

        //WinLoss - Win

        private UcChartXYRankBarViewModel _UcChartXYWinBarVM;
        public UcChartXYRankBarViewModel UcChartXYWinBarVM {
            get {
                if (_UcChartXYWinBarVM == null) {
                    _UcChartXYWinBarVM = new UcChartXYRankBarViewModel() {
                        ChartWidth = 930,
                        ColorOptList = MDChartRollingColorOptLst.OptionsColorFilter_WL,
                        IsUseBarColorizer = true,
                        RangeMultipleValue = 10,
                        BarDataList = null,
                        ChartTitle = Lang.wWinLossRank_Win
                    };
                }
                return _UcChartXYWinBarVM;
            }
        }

        //WinLoss - Loss

        private UcChartXYRankBarViewModel _UcChartXYLossBarVM;
        public UcChartXYRankBarViewModel UcChartXYLossBarVM {
            get {
                if (_UcChartXYLossBarVM == null) {
                    _UcChartXYLossBarVM = new UcChartXYRankBarViewModel() {
                        ChartWidth = 930,
                        ColorOptList = MDChartRollingColorOptLst.OptionsColorFilter_WL,
                        IsUseBarColorizer = true,
                        RangeMultipleValue = 10,
                        BarDataList = null,
                        ChartTitle = Lang.wWinLossRank_Loss
                    };
                }
                return _UcChartXYLossBarVM;
            }
        }
        #endregion "排名"

        //需求及投訴個案 
        private UcChartXYBarViewModel _UcChartXYBarDemandAndComplaintVM;
        public UcChartXYBarViewModel UcChartXYBarDemandAndComplaintVM {
            get {
                if (_UcChartXYBarDemandAndComplaintVM == null) {
                    _UcChartXYBarDemandAndComplaintVM = new UcChartXYBarViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_DemandAndComplaint
                    };
                }
                return _UcChartXYBarDemandAndComplaintVM;
            }
        }


        #region "Tracking"
        private UCMDAgentListViewModel _UCMDAgentListVM;
        public UCMDAgentListViewModel UCMDAgentListVM {
            get {
                if (_UCMDAgentListVM == null) {
                    _UCMDAgentListVM = new UCMDAgentListViewModel() {
                        VisSearchPanel = System.Windows.Visibility.Visible
                    };
                }
                return _UCMDAgentListVM;
            }
        }

        private UCMDNewAssignListViewModel _UCMDNewAssignListVM;
        public UCMDNewAssignListViewModel UCMDNewAssignListVM {
            get {
                if (_UCMDNewAssignListVM == null) {
                    _UCMDNewAssignListVM = new UCMDNewAssignListViewModel() {
                        VisSearchPanel = System.Windows.Visibility.Visible
                    };

                }
                return _UCMDNewAssignListVM;
            }
        }

        private UCMDTransferListViewModel _UCMDTransferListVM;
        public UCMDTransferListViewModel UCMDTransferListVM {
            get {
                if (_UCMDTransferListVM == null) {
                    _UCMDTransferListVM = new UCMDTransferListViewModel() {

                    };
                }
                return _UCMDTransferListVM;
            }
        }

        private UCMDAgentTripListViewModel _UCMDAgentTripListVM;
        public UCMDAgentTripListViewModel UCMDAgentTripListVM {
            get {
                if (_UCMDAgentTripListVM == null) {
                    _UCMDAgentTripListVM = new UCMDAgentTripListViewModel() {
                        VisSearchPanel = System.Windows.Visibility.Visible,
                        BaseParentTypeKey = this.TypeKey
                    };
                }
                return _UCMDAgentTripListVM;
            }
        }

        #endregion "Tracking"

        #region 戶口結構
        //戶口主結構 Pie
        private UcChartPieViewModel _UcChartPieAccountMainStructureVM;
        public UcChartPieViewModel UcChartPieAccountMainStructureVM {
            get {
                if (_UcChartPieAccountMainStructureVM == null) {
                    _UcChartPieAccountMainStructureVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtAccountMainStructure,
                        ColorOptList = MDChartAccountStructureColorOptLst.OptionsColor,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieAccountMainStructureVM;
            }
        }

        private UcChartPieViewModel _UcChartPieAccountMainStructure_SummaryVM;
        public UcChartPieViewModel UcChartPieAccountMainStructure_SummaryVM {
            get {
                if (_UcChartPieAccountMainStructure_SummaryVM == null) {
                    _UcChartPieAccountMainStructure_SummaryVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtAccountMainStructure_Summary,
                        ColorOptList = MDChartAccountStructureColorOptLst.OptionsSummaryColor,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieAccountMainStructure_SummaryVM;
            }
        }

        private UcChartPieViewModel _UcChartPieAllAccountVM;
        public UcChartPieViewModel UcChartPieAllAccountVM {
            get {
                if (_UcChartPieAllAccountVM == null) {
                    _UcChartPieAllAccountVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtAllAccount,
                        ColorOptList = MDChartAccountStructureColorOptLst.OptionsColor2,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieAllAccountVM;
            }
        }

        private UcChartPieViewModel _UcChartPieAllCountHeadVM;
        public UcChartPieViewModel UcChartPieAllCountHeadVM {
            get {
                if (_UcChartPieAllCountHeadVM == null) {
                    _UcChartPieAllCountHeadVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtAllCountHead,
                        ColorOptList = MDChartAccountStructureColorOptLst.OptionsColor2,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieAllCountHeadVM;
            }
        }

        private UcChartPieViewModel _UcChartPieAllAgentVM;
        public UcChartPieViewModel UcChartPieAllAgentVM {
            get {
                if (_UcChartPieAllAgentVM == null) {
                    _UcChartPieAllAgentVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtAllAgent,
                        ColorOptList = MDChartAccountStructureColorOptLst.OptionsColor2,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieAllAgentVM;
            }
        }

        private UcChartPieViewModel _UcChartPieAllGamblersVM;
        public UcChartPieViewModel UcChartPieAllGamblersVM {
            get {
                if (_UcChartPieAllGamblersVM == null) {
                    _UcChartPieAllGamblersVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtAllGamblers,
                        ColorOptList = MDChartAccountStructureColorOptLst.OptionsColor2,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieAllGamblersVM;
            }
        }

        private UcChartPieViewModel _UcChartPieAllCreditAccountVM;
        public UcChartPieViewModel UcChartPieAllCreditAccountVM {
            get {
                if (_UcChartPieAllCreditAccountVM == null) {
                    _UcChartPieAllCreditAccountVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtAllCreditAccount,
                        ColorOptList = MDChartAccountStructureColorOptLst.OptionsColor2,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieAllCreditAccountVM;
            }
        }

        private UcChartPieViewModel _UcChartPieAgentCreditVM;
        public UcChartPieViewModel UcChartPieAgentCreditVM {
            get {
                if (_UcChartPieAgentCreditVM == null) {
                    _UcChartPieAgentCreditVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtAgentCredit,
                        ColorOptList = MDChartAccountStructureColorOptLst.OptionsColor2,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieAgentCreditVM;
            }
        }

        private UcChartPieViewModel _UcChartPieGamblersCreditVM;
        public UcChartPieViewModel UcChartPieGamblersCreditVM {
            get {
                if (_UcChartPieGamblersCreditVM == null) {
                    _UcChartPieGamblersCreditVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtGamblersCredit,
                        ColorOptList = MDChartAccountStructureColorOptLst.OptionsColor2,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieGamblersCreditVM;
            }
        }
        #endregion

        private List<GetTeamListByUsrIdResult> __teamListByUsrIdResultList;
        public List<GetTeamListByUsrIdResult> TeamList {
            get { return __teamListByUsrIdResultList; }
            set { Set(() => TeamList, ref __teamListByUsrIdResultList, value); }
        }

        private List<Option> _AccountStructureTypeOptionLst = Share.Global.OptionLst.MDChartAccountStructureSelectTypeLst.Options;
        public List<Option> AccountStructureTypeOptionLst {

            get {
                return _AccountStructureTypeOptionLst;
            }
            set { Set(() => AccountStructureTypeOptionLst, ref _AccountStructureTypeOptionLst, value); }
        }

        private List<Option> _MemberList;
        public List<Option> MemberList {
            get { return _MemberList; }
            set { Set(() => MemberList, ref _MemberList, value); }
        }

        #endregion "getter and setter"


        #region ICommand
        private ICommand _TypeChangedCommand;
        public ICommand TypeChangedCommand {
            get {
                if (_TypeChangedCommand == null) {
                    _TypeChangedCommand = new RelayCommand<object>((param) => OnTypeChangedCommand(param));
                }
                return _TypeChangedCommand;
            }
        }

        private ICommand _ShowPage_Command;
        public ICommand ShowPage_Command {
            get {
                if (_ShowPage_Command == null) {
                    _ShowPage_Command = new RelayCommand<object>((param) => OnShowPageCommand(param));
                }
                return _ShowPage_Command;
            }
        }

        private ICommand _AccountStructureTypeChangedCommand;
        public ICommand AccountStructureTypeChangedCommand {
            get {
                if (_AccountStructureTypeChangedCommand == null) {
                    _AccountStructureTypeChangedCommand = new RelayCommand<object>((param) => OnAccountStructureTypeChangedCommand(param));
                }
                return _AccountStructureTypeChangedCommand;
            }
        }
        #endregion

        #region "public function"
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.MD_ACCOUNTDATAANALYSIS;
            ModuleTitle = Lang.typeMD_ACCOUNTDATAANALYSIS_Core;
            TitleName = Lang.typeMD_ACCOUNTDATAANALYSIS_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            LoadRegisterData();
            base.Preload();
        }



        public override void Run_SearchCommand() {
            MDMainViewType = MDAccountDataAnalysicPageType.MainChart;
            LoadData();

            base.Run_SearchCommand();
        }

        public override void Run_CloseCommand() {
            if (MDMainViewType == MDAccountDataAnalysicPageType.Tracking) {
                MDMainViewType = MDAccountDataAnalysicPageType.MainChart;
            } else {
                base.Run_CloseCommand();
            }

        }
        #endregion "public function"

        #region "private function"
        private void LoadData() {
            if (_spvm.wCheckBox1 == "Y") {
                LoadChartData();
            } else {
                LoadChartDataFromDb(MDChartTabType.Achieve);
                LoadChartDataFromDb(MDChartTabType.Top);
                LoadChartDataFromDb(MDChartTabType.Contact);
                LoadChartDataFromDb(MDChartTabType.Marker);
                LoadChartDataFromDb(MDChartTabType.PlaceIn);
                LoadChartDataFromDb(MDChartTabType.AccountStructure);
                LoadRollingWinLossFromDB(MDChartBarType.Rolling);
                LoadRollingWinLossFromDB(MDChartBarType.WinLoss, 'Y');
                LoadRollingWinLossFromDB(MDChartBarType.WinLoss, 'N');
            }




        }

        private void LoadTeamDetail() {
            string _role = (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "";
            if (_role != "MEMBER") {

                IsLeader = true;
                VisTeamDetailLst = Visibility.Visible;
                long _usrID = 0;
                long.TryParse(_spvm.wText1, out _usrID);
                UcTeamMemberListVM.TeamGroupID = TeamList.Where(q => q.wYearMth == UcMDChartTopInfoVM.pYearMth && q.wTeamRID == UcMDChartTopInfoVM.TeamRID).Select(s => s.wGroupID).FirstOrDefault();
                UcTeamMemberListVM.GetMDTeamAnalysisRt = new Base.BaseService.GetMDTeamAnalysisRt {
                    pUsrRid = _usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID,
                    pYearMth = (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "",
                    pLineGrp = LoginInfo.wLineGrp,
                    pTeamRID = (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0
                };

            } else {
                VisTeamDetailLst = Visibility.Collapsed;
            }
        }

        private async void LoadChartDataFromDb(MDChartTabType pTabType) {
            try {
                long _usrID = 0;
                long.TryParse(_spvm.wText1, out _usrID);
                string _tabType = pTabType.ToString();

                #region Busy Loading -> true
                switch (pTabType) {
                    case MDChartTabType.Top:
                        IsBusy = true;
                        break;
                    case MDChartTabType.Achieve:
                        IsAchieveBusy = true;
                        break;
                    case MDChartTabType.PlaceIn:
                        IsCheckInBusy = true;
                        break;
                    case MDChartTabType.Marker:
                        IsMarkerBusy = true;
                        break;
                    case MDChartTabType.Contact:
                        IsContectBusy = true;
                        break;
                    case MDChartTabType.AccountStructure:
                        _tabType += "_" + __accountStructureType.ToString();
                        IsAccountStructureBusy = true;
                        break;
                    default:
                        break;
                }
                #endregion

                if (pTabType == MDChartTabType.Top) {
                    // TopAccountData = ChartDbUtil.GetMDTopAccountData(_dataList);
                    LoadTopInfoData();
                    LoadTeamDetail();
                } else {
                    GetMD_AgentDataAnalysisRp _u = await __repository.GetMD_AgentDataAnalysis(new GetMD_AgentDataAnalysisRt() {
                        pUsrRid = _usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID,
                        pTabType = _tabType,
                        pYearMth = (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "",
                        pLineGrp = LoginInfo.wLineGrp,
                        pRole = (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "",
                        pTeamRID = (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0
                    });
                    List<GetMD_AgentDataAnalysisResult> _dataList = _u.wLst.ToList();

                    if (_u.msg == "OK") {
                        LoadChartPieData(_dataList, pTabType);
                        LoadCharXYBarData(_dataList, pTabType);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                    }
                }
            } catch (System.Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {

                #region Busy Loading -> False
                switch (pTabType) {
                    case MDChartTabType.Top:
                        IsBusy = false;
                        break;
                    case MDChartTabType.Achieve:
                        IsAchieveBusy = false;
                        break;
                    case MDChartTabType.PlaceIn:
                        IsCheckInBusy = false;
                        break;
                    case MDChartTabType.Marker:
                        IsMarkerBusy = false;
                        break;
                    case MDChartTabType.Contact:
                        IsContectBusy = false;
                        break;
                    case MDChartTabType.AccountStructure:
                        IsAccountStructureBusy = false;
                        break;
                    default:
                        break;
                }
                #endregion

            }
        }

        private async void LoadRollingWinLossFromDB(MDChartBarType pType, char pIsWin = 'Y') {
            List<GetMD_AgentRollingAndWinLossRankResult> _dataList = null;
            try {
                long _usrID = 0;
                long.TryParse(_spvm.wText1, out _usrID);

                switch (pType) {
                    case MDChartBarType.Rolling:
                        IsRollingRankBusy = true;
                        break;
                    case MDChartBarType.WinLoss:
                        IsWinLossRankBusy = true;
                        break;
                    default:
                        break;
                }

                GetMD_AgentRollingAndWinLossRankRp _u = await __repository.GetMD_AgentRollingAndWinLossRank(new GetMD_AgentRollingAndWinLossRankRt() {
                    pUsrRid = _usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID,
                    pDataTye = pType.ToString(),//Rolling, WinLoss
                    pIsWin = pIsWin,
                    pYearMth = (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "",
                    pLineGrp = LoginInfo.wLineGrp,
                    pRole = (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "",
                    pTeamRID = (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0
                });
                if (_u.msg == "OK") {
                    _dataList = _u.wLst.ToList();
                    if (pType == MDChartBarType.Rolling) {

                        List<ChartXYRankBarModel> _cm_rolling = ChartDbUtil.GetChartXYRollingWinDataList(_dataList.Where(r => r.wRollingRank <= 10).ToList(), pType, pIsWin);
                        foreach (var item in _cm_rolling) {
                            item.wBarColorKey = item.wRank.ToString();
                        }
                        UcChartXYRollingBarVM.BarDataList = _cm_rolling;

                    } else if (pType == MDChartBarType.WinLoss) {
                        List<ChartXYRankBarModel> _cm_wl = ChartDbUtil.GetChartXYRollingWinDataList(_dataList.Where(r => r.wWinLossRank <= 10).ToList(), pType, pIsWin);
                        foreach (var item in _cm_wl) {
                            if (item.wBarValue > 0) {
                                item.wBarColorKey = "2";
                            } else {
                                item.wBarColorKey = "1";
                            }
                        }
                        if (pIsWin == 'Y')
                            UcChartXYWinBarVM.BarDataList = _cm_wl;
                        else if (pIsWin == 'N') {
                            _cm_wl.ForEach(s => s.wBarValue *= -1);
                            UcChartXYLossBarVM.BarDataList = _cm_wl;
                        }
                    }

                } else {
                    _dataList = null;
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                }

            } catch (System.Exception _ex) {
                _dataList = null;
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                if (_dataList == null) {
                    if (pType == MDChartBarType.Rolling) {
                        UcChartXYRollingBarVM.BarDataList = new List<ChartXYRankBarModel>();
                    } else if (pType == MDChartBarType.WinLoss) {
                        UcChartXYWinBarVM.BarDataList = new List<ChartXYRankBarModel>();
                        UcChartXYLossBarVM.BarDataList = new List<ChartXYRankBarModel>();
                    }
                }
                IsRollingRankBusy = false;
                IsWinLossRankBusy = false;
            }
        }

        private async void LoadChartData() {
            List<GetMD_AgentDataAnalysisResult> _dataList = ChartDbDemoRepository.GetMD_AgentDataAnalysis();
            LoadChartPieData(_dataList, MDChartTabType.Achieve);
            LoadChartPieData(_dataList, MDChartTabType.Contact);
            LoadChartPieData(_dataList, MDChartTabType.Marker);
            LoadChartPieData(_dataList, MDChartTabType.PlaceIn);
            LoadChartPieData(_dataList, MDChartTabType.AccountStructure);
            LoadCharXYBarData(_dataList, MDChartTabType.Achieve);
            LoadCharXYBarData(_dataList, MDChartTabType.Marker);
            LoadCharXYBarData(_dataList, MDChartTabType.Contact);
            LoadChartXYRollingWinLossData(ChartDbDemoRepository.GetMD_AgentRollingAndWinLossRank());
            // TopAccountData = ChartDbUtil.GetMDTopAccountData(_dataList);
            LoadTopInfoData();

        }

        private void LoadChartPieData(List<GetMD_AgentDataAnalysisResult> pDataList, MDChartTabType pTabType) {
            if (pTabType == MDChartTabType.Achieve) {
                //1.1業績-> 地區分佈
                List<ChartPieModel> _areaDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.Area, __piePercentBy, true);
                UcChartPieAreaVM.PieDataList = _areaDataList;

                //1.2 業績-> 產品分佈 
                List<ChartPieModel> _productDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.Product, __piePercentBy, true);
                UcChartPieProductVM.PieDataList = _productDataList;

                //1.3 業績-> 現金及借貸業績比例
                List<ChartPieModel> _rollingCashDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.RollingCashAndMarker, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieRollingCashVM.PieDataList = _rollingCashDataList;

                //業績Line2
                //2.1 澳門產品分佈 pie   AreaMacauProduct
                List<ChartPieModel> _areaMacauProductDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.AreaMacauProduct, __piePercentBy, true);
                UcChartPieAreaMacauProductVM.PieDataList = _areaMacauProductDataList;

                //2.2 馬尼拉產品分佈 pie   AreaManilaProduct
                List<ChartPieModel> _areaManilaProductDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.AreaManilaProduct, __piePercentBy, true);
                UcChartPieAreaManilaProductVM.PieDataList = _areaManilaProductDataList;

                //2.3 海外廳轉碼分佈 pie   AreaForeign
                List<ChartPieModel> _areaForeignDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.AreaOversea, __piePercentBy, true);
                UcChartPieAreaForeignVM.PieDataList = _areaForeignDataList;


                //2.4 海外廳產品分佈 pie  AreaForeignProduct
                List<ChartPieModel> _areaForeignProductDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.AreaOverseaProduct, __piePercentBy, true);
                UcChartPieAreaForeignProductVM.PieDataList = _areaForeignProductDataList;
            } else if (pTabType == MDChartTabType.PlaceIn) {
                int _ChartRotation = 0;


                //3.1 入場-> 本月入場
                List<ChartPieModel> _CurYearMthPlaceInDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.CurYearMthPlaceIn, MDChartGroupPercentBy.GroupAgentCnt, true);

                _ChartRotation = ChartDbUtil.GetChartRotation(_CurYearMthPlaceInDataList, MDChartGroupType.CurYearMthPlaceIn);
                UcChartPieAreaCurYearMthPlaceInVM = UpdateUcChartPieRation(UcChartPieAreaCurYearMthPlaceInVM, _ChartRotation);

                UcChartPieAreaCurYearMthPlaceInVM.PieDataList = _CurYearMthPlaceInDataList;

                //3.2 入場-> 批額入場
                List<ChartPieModel> _CreditPlaceInDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.CreditPlaceIn, MDChartGroupPercentBy.GroupAgentCnt, true);

                _ChartRotation = ChartDbUtil.GetChartRotation(_CreditPlaceInDataList, MDChartGroupType.CreditPlaceIn);
                UcChartPieAreaCreditPlaceInVM = UpdateUcChartPieRation(UcChartPieAreaCreditPlaceInVM, _ChartRotation);

                UcChartPieAreaCreditPlaceInVM.PieDataList = _CreditPlaceInDataList;


                //3.3入場-> 現金及借貸入場
                List<ChartPieModel> _CashAndMarkerPlaceInDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.CashAndMarkerPlaceIn, MDChartGroupPercentBy.GroupAgentCnt, true);

                _ChartRotation = ChartDbUtil.GetChartRotation(_CashAndMarkerPlaceInDataList, MDChartGroupType.CashAndMarkerPlaceIn);
                UcChartPieAreaCashAndMarkerPlaceInVM = UpdateUcChartPieRation(UcChartPieAreaCashAndMarkerPlaceInVM, _ChartRotation);
                UcChartPieAreaCashAndMarkerPlaceInVM.PieDataList = _CashAndMarkerPlaceInDataList;


                //3.4 入場-> 類別
                List<ChartPieModel> _TripTypePlaceInDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.TripType, MDChartGroupPercentBy.GroupAgentCnt, true);
                _ChartRotation = ChartDbUtil.GetChartRotation(_TripTypePlaceInDataList, MDChartGroupType.TripType);
                UcChartPieAreaTripTypePlaceInVM = UpdateUcChartPieRation(UcChartPieAreaTripTypePlaceInVM, _ChartRotation);
                UcChartPieAreaTripTypePlaceInVM.PieDataList = _TripTypePlaceInDataList;


                //3.5 入場-> 入場禮遇
                List<ChartPieModel> _PlaceInGiftDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.PlaceInGift, MDChartGroupPercentBy.GroupAgentCnt, true);
                _ChartRotation = ChartDbUtil.GetChartRotation(_PlaceInGiftDataList, MDChartGroupType.PlaceInGift);
                UcChartPieAreaPlaceInGiftVM = UpdateUcChartPieRation(UcChartPieAreaPlaceInGiftVM, _ChartRotation);
                UcChartPieAreaPlaceInGiftVM.PieDataList = _PlaceInGiftDataList;

                //3.6 入場-> 入場記錄
                List<ChartPieModel> _AreaPlaceInRecordDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.PlaceInRecord, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAreaPlaceInRecordVM.PieDataList = _AreaPlaceInRecordDataList;
            } else if (pTabType == MDChartTabType.Marker) {

                //4.1 借貸-> 批額戶口
                List<ChartPieModel> _AreaCreditDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.Credit, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAreaCreditVM.PieDataList = _AreaCreditDataList;

                //4.2 借貸-> 過期額
                List<ChartPieModel> _AreaOverdueDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.Overdue, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAreaOverdueVM.PieDataList = _AreaOverdueDataList;

                //4.3 借貸-> 最長過期天數
                List<ChartPieModel> _AreaDayPassDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.DayPass, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAreaDayPassVM.PieDataList = _AreaDayPassDataList;

                //4.4 借貸-> 本月批額轉碼倍數
                List<ChartPieModel> _AreaRollingRatioDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.RollingRatio, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAreaRollingRatioVM.PieDataList = _AreaRollingRatioDataList;
            } else if (pTabType == MDChartTabType.Contact) {
                //5.1 接觸-> 本月戶口接觸
                List<ChartPieModel> _AreaContactAgentCntDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.ContactAgentCnt, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAreaContactAgentCntVM.PieDataList = _AreaContactAgentCntDataList;

                //5.2 接觸-> 本月接觸類型
                List<ChartPieModel> _AreaContactTypeAgentCntDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.ContactTypeAgentCnt, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAreaContactTypeAgentCntVM.PieDataList = _AreaContactTypeAgentCntDataList;
            } else if (pTabType == MDChartTabType.AccountStructure) {
                //6.1 戶口結構-> 戶口主結構
                List<ChartPieModel> _AccountMainStructureDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.AccountMainStructure, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAccountMainStructureVM.PieDataList = _AccountMainStructureDataList;

                //6.2 戶口結構-> 戶口主結構(總結)
                List<ChartPieModel> _AccountMainStructure_SummaryDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.AccountMainStructure_Summary, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAccountMainStructure_SummaryVM.PieDataList = _AccountMainStructure_SummaryDataList;

                //6.3 戶口結構-> 總客戶
                List<ChartPieModel> _AllAccountDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.AllAccount, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAllAccountVM.PieDataList = _AllAccountDataList;

                //6.4 戶口結構-> 總客戶
                List<ChartPieModel> _AllCountHeadDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.AllCountHead, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAllCountHeadVM.PieDataList = _AllCountHeadDataList;

                //6.5 戶口結構-> 代理總客戶
                List<ChartPieModel> _AllAgentDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.AllAgent, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAllAgentVM.PieDataList = _AllAgentDataList;

                //6.6 戶口結構-> 玩家總客戶
                List<ChartPieModel> _AllGamblersDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.AllGamblers, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAllGamblersVM.PieDataList = _AllGamblersDataList;

                //6.7 戶口結構-> 總批額戶
                List<ChartPieModel> _AllCreditAccountDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.AllCreditAccount, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAllCreditAccountVM.PieDataList = _AllCreditAccountDataList;

                //6.8 戶口結構-> 代理有批額戶
                List<ChartPieModel> _AgentCreditDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.AgentCredit, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAgentCreditVM.PieDataList = _AgentCreditDataList;

                //6.9 戶口結構-> 玩家有批額戶
                List<ChartPieModel> _GamblersCreditDataList = ChartDbUtil.GetChartPieDataList(pDataList, MDChartGroupType.GamblersCredit, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieGamblersCreditVM.PieDataList = _GamblersCreditDataList;
            }


        }

        private void LoadCharXYBarData(List<GetMD_AgentDataAnalysisResult> pDataList, MDChartTabType pTabType) {
            if (pTabType == MDChartTabType.Achieve) {
                //海外團出團次數
                List<ChartXYBarModel> _foreignTourDataList = ChartDbUtil.GetXYBarDataList(pDataList, MDChartGroupType.ForeignTourCnt);
                UcChartXYBarForeignTourVM.BarDataList = _foreignTourDataList;
            } else if (pTabType == MDChartTabType.Marker) {
                //新增批額戶口
                UcChartXYBarNewCreditAgentCntVM.BarDataList = ChartDbUtil.GetXYBarDataList(pDataList, MDChartGroupType.NewCreditAgentCnt);
                UcChartXYBarNewCreditAgentCntVM.Bar2DataList = ChartDbUtil.GetXYBarDataList(pDataList, MDChartGroupType.NewCreditAgentCnt, true);
            } else if (pTabType == MDChartTabType.Contact) {
                //接觸-->累計約見/需求/投訴  
                UcChartXYBarContactTypeCntVM.BarDataList = ChartDbUtil.GetXYBarDataList(pDataList, MDChartGroupType.ContactTypeCnt);
                UcChartXYBarContactTypeCntVM.Bar2DataList = ChartDbUtil.GetXYBarDataList(pDataList, MDChartGroupType.ContactTypeCnt, true);
                //接觸-->需求及投訴個案 
                UcChartXYBarAgentComplaintCntVM.BarDataList = ChartDbUtil.GetXYBarDataList(pDataList, MDChartGroupType.AgentComplaintCnt);
                UcChartXYBarAgentComplaintCntVM.Bar2DataList = ChartDbUtil.GetXYBarDataList(pDataList, MDChartGroupType.AgentComplaintCnt, true);
            }


        }

        private void LoadChartXYRollingWinLossData(List<GetMD_AgentRollingAndWinLossRankResult> pDataList) {
            //Rolling轉碼排行 
            UcChartXYRollingBarVM.BarDataList = ChartDbUtil.GetChartXYRollingWinDataList(pDataList, MDChartBarType.Rolling);
            UcChartXYWinBarVM.BarDataList = ChartDbUtil.GetChartXYRollingWinDataList(pDataList, MDChartBarType.WinLoss, 'Y');
            UcChartXYLossBarVM.BarDataList = ChartDbUtil.GetChartXYRollingWinDataList(pDataList, MDChartBarType.WinLoss, 'N');
        }

        private void OnTypeChangedCommand(object param) {
            if (param.ToString() != __piePercentBy.ToString()) {
                if (param.ToString() == MDChartGroupPercentBy.GroupAgentCnt.ToString()) {
                    __piePercentBy = MDChartGroupPercentBy.GroupAgentCnt;
                } else if (param.ToString() == MDChartGroupPercentBy.GroupAmt.ToString()) {
                    __piePercentBy = MDChartGroupPercentBy.GroupAmt;
                }

                LoadChartDataFromDb(MDChartTabType.Achieve);
            }
        }

        private UcChartPieViewModel UpdateUcChartPieRation(UcChartPieViewModel pVm, int pChartRation) {
            string _ChartTitle = pVm.ChartTitle;
            List<Option> _colorOptList = pVm.ColorOptList;
            bool _IsVisChartTitle = pVm.IsVisChartTitle;
            int _ChartWidth = pVm.ChartWidth;
            int _ChartHeight = pVm.ChartHeight;
            System.Windows.Visibility _IsVisChartLastDesc = pVm.IsVisChartLastDesc;
            System.Windows.Media.SweepDirection _ChartSweepDirection = pVm.ChartSweepDirection;
            DevExpress.Xpf.Charts.ResolveOverlappingMode _ChartResolveOverlappingMode = pVm.ChartResolveOverlappingMode;

            pVm.Cleanup();
            pVm = new UcChartPieViewModel() {
                ChartTitle = _ChartTitle,
                ColorOptList = _colorOptList,
                IsVisChartTitle = _IsVisChartTitle,
                ChartRotation = pChartRation,
                ChartWidth = _ChartWidth,
                ChartHeight = _ChartHeight,
                IsVisChartLastDesc = _IsVisChartLastDesc,
                ChartSweepDirection = _ChartSweepDirection,
                ChartResolveOverlappingMode = _ChartResolveOverlappingMode
            };
            return pVm;
        }

        private void LoadRegisterData() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }



        private void OnCreatePageFromChart(ChartDisplayModelMessage _message) {
            if (_message != null && !string.IsNullOrEmpty(_message.wGroupTypeCode)) {
                long _usrID = 0;
                long.TryParse(_spvm.wText1, out _usrID);
                bool _isSameNewAssignYearMth = UCMDNewAssignListVM.YearMth == _spvm.UcDateVM.wYearMth;
                bool _isSameTransferYearMth = UCMDTransferListVM.YearMth == _spvm.UcDateVM.wYearMth;
                _usrID = (_usrID == 0) ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID;
                ScrollToPosition = 0;


                UCMDAgentListVM.SearchPanelVM.ClearControl();
                UCMDAgentListVM.SearchPanelVM.AddControl("wGroupType", _message.wGroupTypeCode);
                //UCMDAgentListVM.SearchPanelVM.AddControl("wYearMth", _spvm.UcDateVM.wYearMth);
                UCMDAgentListVM.YearMth = _spvm.UcDateVM.wYearMth;
                UCMDAgentListVM.Role = _spvm.UcList2VM.SelectedItem.wDescr ?? "";
                UCMDAgentListVM.TeamRID = long.Parse(_spvm.UcList1VM.SelectedItem.Key ?? "0");
                UCMDNewAssignListVM.YearMth = _spvm.UcDateVM.wYearMth;
                UCMDNewAssignListVM.Role = _spvm.UcList2VM.SelectedItem.wDescr ?? "";
                UCMDNewAssignListVM.TeamRID = long.Parse(_spvm.UcList1VM.SelectedItem.Key ?? "0");
                UCMDTransferListVM.YearMth = _spvm.UcDateVM.wYearMth;
                UCMDTransferListVM.Role = _spvm.UcList2VM.SelectedItem.wDescr ?? "";
                UCMDTransferListVM.TeamRID = long.Parse(_spvm.UcList1VM.SelectedItem.Key ?? "0");
                UCMDAgentTripListVM.SearchPanelVM.ClearControl();
                UCMDAgentTripListVM.SearchPanelVM.AddControl("wGroupType", _message.wGroupTypeCode);
                UCMDAgentTripListVM.YearMth = _spvm.UcDateVM.wYearMth;
                UCMDAgentTripListVM.Role = _spvm.UcList2VM.SelectedItem.wDescr ?? "";
                UCMDAgentTripListVM.TeamRID = long.Parse(_spvm.UcList1VM.SelectedItem.Key ?? "0");

                OpenTrackingView(_usrID, _isSameNewAssignYearMth, _isSameTransferYearMth);

                MDMainViewType = MDAccountDataAnalysicPageType.Tracking;
            } else {
                ShowMessage(DialogType.Information, Lang.txtNoData);
            }

        }

        private void LoadTopInfoData() {
            long _usrID = 0;
            long.TryParse(_spvm.wText1, out _usrID);
            UcMDChartTopInfoVM.pYearMth = (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "";
            UcMDChartTopInfoVM.UsrID = _usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID;
            UcMDChartTopInfoVM.Role = (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "";
            UcMDChartTopInfoVM.TeamRID = (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0;
            UcMDChartTopInfoVM.TeamGroupID = TeamList.Where(q => q.wYearMth == UcMDChartTopInfoVM.pYearMth && q.wTeamRID == UcMDChartTopInfoVM.TeamRID).Select(s => s.wGroupID).FirstOrDefault();
            UcMDChartTopInfoVM.PreLoad();

        }

        private void UpdateMainViewVis() {
            switch (MDMainViewType) {
                case MDAccountDataAnalysicPageType.MainChart:
                    VisMainChart = Visibility.Visible;
                    VisTracking = Visibility.Collapsed;
                    VisNewAssignLst = Visibility.Collapsed;
                    VisTransferLst = Visibility.Collapsed;
                    if (IsLeader) VisTeamDetailLst = Visibility.Visible;
                    break;
                case MDAccountDataAnalysicPageType.Tracking:
                    VisMainChart = Visibility.Collapsed;
                    VisTracking = Visibility.Visible;
                    VisNewAssignLst = Visibility.Collapsed;
                    VisTransferLst = Visibility.Collapsed;
                    if (IsLeader) VisTeamDetailLst = Visibility.Collapsed;
                    break;
                case MDAccountDataAnalysicPageType.NewAssign:
                    if (VisNewAssignLst == Visibility.Collapsed)
                        VisNewAssignLst = Visibility.Visible;
                    else
                        VisNewAssignLst = Visibility.Collapsed;
                    break;
                case MDAccountDataAnalysicPageType.Transfer:
                    if (VisTransferLst == Visibility.Collapsed)
                        VisTransferLst = Visibility.Visible;
                    else
                        VisTransferLst = Visibility.Collapsed;
                    break;
                default:
                    VisMainChart = Visibility.Visible;
                    VisTracking = Visibility.Collapsed;
                    VisNewAssignLst = Visibility.Collapsed;
                    VisTransferLst = Visibility.Collapsed;
                    if (IsLeader) VisTeamDetailLst = Visibility.Visible;
                    break;
            }
        }

        private void OnShowPageCommand(object pParam) {
            if (pParam.ToString() == "MAINCHART")
                MDMainViewType = MDAccountDataAnalysicPageType.MainChart;
            else if (pParam.ToString() == "NEWASSIGN")
                MDMainViewType = MDAccountDataAnalysicPageType.NewAssign;
            else if (pParam.ToString() == "TRANSFER")
                MDMainViewType = MDAccountDataAnalysicPageType.Transfer;
        }

        private void UcMDChartTopInfoVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            bool _openTracking = false;
            bool _isSameNewAssignYearMth = UCMDNewAssignListVM.YearMth == _spvm.UcDateVM.wYearMth;
            bool _isSameTransferYearMth = UCMDTransferListVM.YearMth == _spvm.UcDateVM.wYearMth;
            string _sort = "DEFAULT";
            ScrollToPosition = -1;
            switch (e.PropertyName) {
                case "TotalAgentCnt":
                    _openTracking = true;
                    _sort = "ROLLING";
                    break;
                case "TmpNewAgentCnt":
                    _openTracking = true;
                    ScrollToPosition = 2;
                    break;
                case "NewRemoveAgentCnt":
                    _openTracking = true;
                    ScrollToPosition = 3;
                    break;
                case "TotalAchieveTeamRank":
                    _openTracking = true;
                    break;
            }

            if (_openTracking) {
                long _usrID = 0;
                long.TryParse(_spvm.wText1, out _usrID);
                _usrID = (_usrID == 0) ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID;

                UCMDAgentListVM.SearchPanelVM.ClearControl();
                //UCMDAgentListVM.SearchPanelVM.AddControl("wYearMth", _spvm.UcDateVM.wYearMth);
                UCMDAgentListVM.Sort = _sort;
                UCMDAgentListVM.YearMth = _spvm.UcDateVM.wYearMth;
                UCMDAgentListVM.Role = _spvm.UcList2VM.SelectedItem.wDescr ?? "";
                UCMDAgentListVM.TeamRID = long.Parse(_spvm.UcList1VM.SelectedItem.Key ?? "0");
                UCMDNewAssignListVM.YearMth = _spvm.UcDateVM.wYearMth;
                UCMDNewAssignListVM.Role = _spvm.UcList2VM.SelectedItem.wDescr ?? "";
                UCMDNewAssignListVM.TeamRID = long.Parse(_spvm.UcList1VM.SelectedItem.Key ?? "0");
                UCMDTransferListVM.YearMth = _spvm.UcDateVM.wYearMth;
                UCMDTransferListVM.Role = _spvm.UcList2VM.SelectedItem.wDescr ?? "";
                UCMDTransferListVM.TeamRID = long.Parse(_spvm.UcList1VM.SelectedItem.Key ?? "0");
                UCMDAgentTripListVM.YearMth = _spvm.UcDateVM.wYearMth;
                UCMDAgentTripListVM.Role = _spvm.UcList2VM.SelectedItem.wDescr ?? "";
                UCMDAgentTripListVM.TeamRID = long.Parse(_spvm.UcList1VM.SelectedItem.Key ?? "0");
                OpenTrackingView(_usrID, _isSameNewAssignYearMth, _isSameTransferYearMth);
                MDMainViewType = MDAccountDataAnalysicPageType.Tracking;
            }
        }

        private void OpenTrackingView(long _pUsrID, bool _pIsSameNewAssignYearMth = false, bool _pIsSameTransferYearMth = false) {
            UCMDAgentListVM.UsrID = _pUsrID.ToString();
            UCMDNewAssignListVM.UsrID = _pUsrID.ToString();
            UCMDTransferListVM.UsrID = _pUsrID.ToString();

            UCMDAgentListVM.SearchLstCommand.Execute(null);
            if (!_pIsSameNewAssignYearMth)
                UCMDNewAssignListVM.SearchLstCommand.Execute(null);
            if (!_pIsSameTransferYearMth)
                UCMDTransferListVM.SearchLstCommand.Execute(null);
            UCMDAgentTripListVM.SearchLstCommand.Execute(null);
            ScrollToPosition = -1;
        }

        private async Task GetTeamList() {
            try {
                GetTeamListByUsrIdRt _rt = new GetTeamListByUsrIdRt() {
                    pUsrId = LoginInfo.wUserRid.ToString()
                };

                GetTeamListByUsrIdRp _rp = await __repository.GetTeamListByUsrId(_rt);

                //_lst.Add(new Option() { Title = Lang.btnSelAll, Key = "0", wDescr = "" });
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        TeamList = _rp.wLst.ToList<GetTeamListByUsrIdResult>();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

                filterTeamListByYearMonth();
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void OnAccountStructureTypeChangedCommand(object param) {
            if (param.ToString() != __accountStructureType.ToString()) {
                if (param.ToString() == MDChartAccountStructureCount.AGENT.ToString()) {
                    __accountStructureType = MDChartAccountStructureCount.AGENT;
                } else if (param.ToString() == MDChartAccountStructureCount.ROLLTRAN.ToString()) {
                    __accountStructureType = MDChartAccountStructureCount.ROLLTRAN;
                }

                LoadChartDataFromDb(MDChartTabType.AccountStructure);
            }
        }

        private async Task LoadTeamMemberList(long pTeamRid = 0) {
            List<Option> _mbrList = new List<Option>();

            try {
                if (pTeamRid > 0) {
                    GetTeamMemberList_MarketingRp _u = await __repository.GetTeamMemberList_MarketingAsync(new GetTeamMemberList_MarketingRt() { pTeamRid = pTeamRid, pYearMth = (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "" });

                    if (_u.msg == "OK" && _u.wRecordCount > 0) {
                        foreach (GetTeamMemberList_MarketingResult _item in _u.wLst.Where(s => s.wRole == "MEMBER" || s.wUsrRID == (LoginInfo.wUserRid ?? 0))) {
                            _mbrList.Add(new Option { Title = _item.wCName, Key = _item.wUsrRID.ToString(), wDescr = _item.wRole });
                        }
                    }
                } else {
                    _mbrList.Add(new Option { Title = string.Empty, Key = (LoginInfo.wUserRid ?? 0).ToString(), wDescr = string.Empty });
                }

                MemberList = _mbrList;
            } catch (Exception _ex) {
            }
        }
        #endregion "private function"
    }
}
