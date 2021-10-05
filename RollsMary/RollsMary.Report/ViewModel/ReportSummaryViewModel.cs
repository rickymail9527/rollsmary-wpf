using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Helpers;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Report.Helpers;
using RollsMary.Report.Model;
using RollsMary.Report.ReportService;
using RollsMary.Report.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Reflection;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Data;

namespace RollsMary.Report.ViewModel {

    public class ReportSummaryViewModel : ViewModelBase {

        public override void Cleanup() {

            if (__reportGroupList != null && __reportGroupList.Count() > 0) {
                foreach (var item in __reportGroupList) {
                    item.Group.PropertyChanged -= Group_PropertyChanged;
                }
            }
            //Clean all the vm which u use in this vm
            if (__ucCompanyVM != null)
                __ucCompanyVM.Cleanup();
            if (__ucAgentCdVM != null)
                __ucAgentCdVM.Cleanup();
            if (__ucAgentCd_I_VM != null)
                __ucAgentCd_I_VM.Cleanup();
            if (__ucLevelSetVM != null)
                __ucLevelSetVM.Cleanup();
            if (__ucDateTimePeriodVM != null)
                __ucDateTimePeriodVM.Cleanup();
            if (__ucDateIssueTimePeriodVM != null)
                __ucDateIssueTimePeriodVM.Cleanup();
            if (__ucRbtDateVM != null)
                __ucRbtDateVM.Cleanup();
            if (__ucRbtDateShiftVM != null)
                __ucRbtDateShiftVM.Cleanup();
            if (__ucDepSearchVM != null)
                __ucDepSearchVM.Cleanup();
            if (__ucCustVM != null)
                __ucCustVM.Cleanup();
            if (__ucAgentSummaryLabelVM != null)
                __ucAgentSummaryLabelVM.Cleanup();
            if (__ucDepartmentVM != null)
                __ucDepartmentVM.Cleanup();
            if (__ucQuestionnaireVM != null)
                __ucQuestionnaireVM.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ReportSummaryViewModel>(TypeKey);
        }

        #region private properties

        private ReportRepository __repository = new ReportRepository();
        private bool __isToggleClicked = false;
        private bool __isSelected;
        private bool __isShowTextBox;
        private bool __isShowDatePicker;
        private bool __isShowComboBox;
        private bool __isShowListBox;
        private bool __isShowMutiListBox;
        private bool __isShowMutiCheckList;
        private bool __isShowCheckBox;
        private bool __isShowUC_COMP;
        private bool __isShowUC_AGENT;
        private bool __isShowUC_AGENT_R;
        private bool __isShowUC_AGENT_I;
        private bool __isShowUC_LEVELSET;
        private bool __isShowUC_DATE_P;
        private bool __isShowUC_DATE_IS;
        private bool __isShowUC_DATE_DR;
        private bool __isShowUC_DATE;
        private bool __isShowUC_DEPSEARCH;

        private bool __isShowRbtUC_DATE_S;
        private bool __isShowRbtUC_DATE;
        private bool __isShowUC_DATE_S;
        private bool __isCheckDATE_P;
        private bool __isCheckDATE_S;
        private bool __isCheckDATE;
        private bool __isShowUCIntRange;
        private bool __isShowUC_CUST;
        private bool __isShowUC_FXRATE;
        private bool __isShowUC_LABEL;
        private bool __isShowUC_DEPT;
        private bool __isShowUC_QUE;
        private bool __IsShowSearchPanelVM;

        private bool __isShowTitle = false;
        private string __curTitleName;


        private string __crtFunCd;

        private ObservableCollection<GetReportListResult> __reportList;
        private ObservableCollection<ReportSysGroupModel> __reportGroupList = new ObservableCollection<ReportSysGroupModel>();
        private List<GetParamListResult> __paramList;
        private ScrollViewer __scrollViewer;
        private List<ListBox> __listBoxList = new List<ListBox>();
        private string __lastSysGroup = string.Empty;

        #endregion private properties

        public ReportSummaryViewModel() {
            InintData();
            LoadRptData();
            GroupItemRightCommand = new RelayCommand(OnGroupItemRightCommand);
            ScrollViewerLoadedCommand = new RelayCommand<object>(OnScrollViewerLoadedCommand);
            ListBoxPreviewMouseWheelCommand = new RelayCommand<object>(OnListBoxPreviewMouseWheelCommand);
            ListBoxLoadedCommand = new RelayCommand<object>(OnListBoxLoadedCommand);
            SearchReportCommand = new RelayCommand<string>(OnSearchReportCommand);
            SelectReportCommand = new RelayCommand(OnSelectReportCommand);
            ResetReportCommand = new RelayCommand(OnResetReportCommand);

        }



        #region commands

        public RelayCommand GroupItemRightCommand { get; set; }
        public RelayCommand<object> ScrollViewerLoadedCommand { get; set; }
        public RelayCommand<object> ListBoxPreviewMouseWheelCommand { get; set; }
        public RelayCommand<object> ListBoxLoadedCommand { get; set; }
        public RelayCommand<string> SearchReportCommand { get; set; }

        public RelayCommand SelectReportCommand { get; set; }
        public RelayCommand ResetReportCommand { get; set; }
        public RelayCommand ResetExpendCommand { get; set; }


        #endregion commands

        #region getters and setters

        public ObservableCollection<GetReportListResult> ReportItems {
            get { return __reportList; }
            set {
                Set(() => ReportItems, ref __reportList, value);
            }
        }

        public ObservableCollection<ReportSysGroupModel> ReportGroupList {
            get { return __reportGroupList; }
            set {
                //if (__reportGroupList != null && __reportGroupList.Count() > 0) {
                //    foreach (var item in __reportGroupList) {
                //        item.Group.PropertyChanged -= Group_PropertyChanged;
                //    }
                //}
                Set(() => ReportGroupList, ref __reportGroupList, value);
                if (__reportGroupList != null && __reportGroupList.Count() > 0) {
                    foreach (var item in __reportGroupList) {
                        item.Group.PropertyChanged += Group_PropertyChanged;
                    }
                }
            }
        }

        private void Group_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "IsExpanded") {
                SetButtonExpendedProperty();
            }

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

        private List<GetTeamListByUsrIdResult> __teamListByUsrIdResultList;
        public List<GetTeamListByUsrIdResult> TeamList {
            get { return __teamListByUsrIdResultList; }
            set { Set(() => TeamList, ref __teamListByUsrIdResultList, value); }
        }

        private bool __IsLeader = false;
        public bool IsLeader {
            get { return __IsLeader; }
            set { Set(() => IsLeader, ref __IsLeader, value); }
        }

        private List<Option> _MemberList;
        public List<Option> MemberList {
            get { return _MemberList; }
            set { Set(() => MemberList, ref _MemberList, value); }
        }

        private ObservableCollection<InsertTextBox> __insertTextBoxs;
        public ObservableCollection<InsertTextBox> InsertTextBoxs {
            get { return __insertTextBoxs; }
            set { Set(() => InsertTextBoxs, ref __insertTextBoxs, value); }
        }

        private ObservableCollection<InsertDatePicker> __insertDatePicker;
        public ObservableCollection<InsertDatePicker> InsertDatePickers {
            get { return __insertDatePicker; }
            set { Set(() => InsertDatePickers, ref __insertDatePicker, value); }
        }

        private ObservableCollection<InsertComboBox> __insertComboBox;
        public ObservableCollection<InsertComboBox> InsertComboBoxs {
            get { return __insertComboBox; }
            set { Set(() => InsertComboBoxs, ref __insertComboBox, value); }
        }

        private ObservableCollection<InsertListBox> __insertListBox;
        public ObservableCollection<InsertListBox> InsertListBoxs {
            get { return __insertListBox; }
            set { Set(() => InsertListBoxs, ref __insertListBox, value); }
        }

        private ObservableCollection<InsertListBox> __insertMutiListBox;
        public ObservableCollection<InsertListBox> InsertMutiListBoxs {
            get { return __insertMutiListBox; }
            set { Set(() => InsertMutiListBoxs, ref __insertMutiListBox, value); }
        }

        private ObservableCollection<InsertListBox> __insertMutiCheckList;
        public ObservableCollection<InsertListBox> InsertMutiCheckList {
            get { return __insertMutiCheckList; }
            set { Set(() => InsertMutiCheckList, ref __insertMutiCheckList, value); }
        }

        private ObservableCollection<InsertCheckBox> __insertCheckBox;
        public ObservableCollection<InsertCheckBox> InsertCheckBoxs {
            get { return __insertCheckBox; }
            set {
                Set(() => InsertCheckBoxs, ref __insertCheckBox, value);
            }
        }

        private void Checked_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "wIsChecked") {
                if (UcAgentCdVM != null) {
                    if (__insertCheckBox.FirstOrDefault(p => p.wParamName == "pIncludeInactiveAccount={0}").wIsChecked == true) {
                        UcAgentCdVM.IncludeTerminate = "Y";
                    } else {
                        UcAgentCdVM.IncludeTerminate = "";
                    }
                }
            }

        }

        private ObservableCollection<InsertDate> __insertDate;
        public ObservableCollection<InsertDate> InsertDates {
            get { return __insertDate; }
            set { Set(() => InsertDates, ref __insertDate, value); }
        }

        private ObservableCollection<InsertUcDateTimePeriodVM> __insertUcDateTimePeriodList;
        public ObservableCollection<InsertUcDateTimePeriodVM> InsertUcDateTimePeriodList {
            get { return __insertUcDateTimePeriodList; }
            set { Set(() => InsertUcDateTimePeriodList, ref __insertUcDateTimePeriodList, value); }
        }

        private ObservableCollection<InsertUcIntRangeVM> __insertUcIntRangeList;
        public ObservableCollection<InsertUcIntRangeVM> InsertUcIntRangeList {
            get { return __insertUcIntRangeList; }
            set { Set(() => InsertUcIntRangeList, ref __insertUcIntRangeList, value); }
        }

        private GetReportListResult __SelectedItemResult;
        public GetReportListResult SelectedItemResult {
            get { return __SelectedItemResult; }
            set {
                if (__SelectedItemResult != value && value != null) {
                    Set(() => SelectedItemResult, ref __SelectedItemResult, value);
                    OnSelectedItemChanged(__SelectedItemResult);
                }


            }
        }

        private UcCompanyViewModel __ucCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get { return __ucCompanyVM; }
            set { Set(() => UcCompanyVM, ref __ucCompanyVM, value); }
        }

        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get { return __ucAgentCdVM; }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }

        private UcAgentViewModel __ucAgentCd_I_VM;
        public UcAgentViewModel UcAgentCd_I_VM {
            get { return __ucAgentCd_I_VM; }
            set { Set(() => UcAgentCd_I_VM, ref __ucAgentCd_I_VM, value); }
        }

        private UcLevelSetViewModel __ucLevelSetVM;
        public UcLevelSetViewModel UcLevelSetVM {
            get { return __ucLevelSetVM; }
            set { Set(() => UcLevelSetVM, ref __ucLevelSetVM, value); }
        }

        private UcDateTimePeriodViewModel __ucDateTimePeriodVM;
        public UcDateTimePeriodViewModel UcDateTimePeriodVM {
            get { return __ucDateTimePeriodVM; }
            set { Set(() => UcDateTimePeriodVM, ref __ucDateTimePeriodVM, value); }
        }

        private UcDateTimePeriodViewModel __ucDateIssueTimePeriodVM;
        public UcDateTimePeriodViewModel UcDateIssueTimePeriodVM {
            get { return __ucDateIssueTimePeriodVM; }
            set { Set(() => UcDateIssueTimePeriodVM, ref __ucDateIssueTimePeriodVM, value); }
        }

        private UcDateViewModel __ucRbtDateVM;
        public UcDateViewModel UcRbtDateVM {
            get { return __ucRbtDateVM; }
            set { Set(() => UcRbtDateVM, ref __ucRbtDateVM, value); }
        }

        private UcDateShiftViewModel __ucRbtDateShiftVM;
        public UcDateShiftViewModel UcRbtDateShiftVM {
            get { return __ucRbtDateShiftVM; }
            set { Set(() => UcRbtDateShiftVM, ref __ucRbtDateShiftVM, value); }
        }

        private UcDepositSearchViewModel __ucDepSearchVM;
        public UcDepositSearchViewModel UcDepSearchVM {
            get { return __ucDepSearchVM; }
            set { Set(() => UcDepSearchVM, ref __ucDepSearchVM, value); }
        }

        private UcIntRangeViewModel __ucIntRangeVM;
        public UcIntRangeViewModel UcIntRangeVM {
            get { return __ucIntRangeVM; }
            set { Set(() => UcIntRangeVM, ref __ucIntRangeVM, value); }
        }

        private UcCustomerIDViewModel __ucCustVM;
        public UcCustomerIDViewModel UcCustVM {
            get { return __ucCustVM; }
            set { Set(() => UcCustVM, ref __ucCustVM, value); }
        }

        private UcMthEndFxRateViewModel __ucMthEndFxRateVM;
        public UcMthEndFxRateViewModel UcMthEndFxRateVM {
            get { return __ucMthEndFxRateVM; }
            set { Set(() => UcMthEndFxRateVM, ref __ucMthEndFxRateVM, value); }
        }

        private UcAgentLabelListViewModel __ucAgentSummaryLabelVM;
        public UcAgentLabelListViewModel UcAgentSummaryLabelVM {
            get { return __ucAgentSummaryLabelVM; }
            set { Set(() => UcAgentSummaryLabelVM, ref __ucAgentSummaryLabelVM, value); }
        }

        private UcDepartmentViewModel __ucDepartmentVM;
        public UcDepartmentViewModel UcDepartmentVM {
            get { return __ucDepartmentVM; }
            set { Set(() => UcDepartmentVM, ref __ucDepartmentVM, value); }
        }

        private UcQuestionnaireViewModel __ucQuestionnaireVM;
        public UcQuestionnaireViewModel UcQuestionnaireVM {
            get { return __ucQuestionnaireVM; }
            set { Set(() => UcQuestionnaireVM, ref __ucQuestionnaireVM, value); }
        }

        private List<Option> __cbSource;
        public List<Option> CbSource {
            get { return __cbSource; }
            set { Set(() => CbSource, ref __cbSource, value); }
        }

        private string __SearchText;
        public string SearchText {
            get { return __SearchText; }
            set {
                Set(() => SearchText, ref __SearchText, value);
                OnSearchReportCommand(__SearchText);
            }
        }

        #region "bool use for Visibility"

        public bool IsShowTitle {
            get { return __isShowTitle; }
            set {
                Set(() => IsShowTitle, ref __isShowTitle, value);
            }
        }

        public string CurTitleName {
            get { return __curTitleName; }
            set {
                Set(() => CurTitleName, ref __curTitleName, value);
            }
        }

        public bool IsToggleClicked {
            get { return __isToggleClicked; }
            set {
                Set(() => IsToggleClicked, ref __isToggleClicked, value);
            }
        }

        public bool IsShowTextBox {
            get { return __isShowTextBox; }
            set {
                Set(() => IsShowTextBox, ref __isShowTextBox, value);
            }
        }

        public bool IsShowDatePicker {
            get { return __isShowDatePicker; }
            set {
                Set(() => IsShowDatePicker, ref __isShowDatePicker, value);
            }
        }

        public bool IsShowComboBox {
            get { return __isShowComboBox; }
            set {
                Set(() => IsShowComboBox, ref __isShowComboBox, value);
            }
        }

        public bool IsShowListBox {
            get { return __isShowListBox; }
            set {
                Set(() => IsShowListBox, ref __isShowListBox, value);
            }
        }

        public bool IsShowMutiListBox {
            get { return __isShowMutiListBox; }
            set {
                Set(() => IsShowMutiListBox, ref __isShowMutiListBox, value);
            }
        }

        public bool IsShowMutiCheckList {
            get { return __isShowMutiCheckList; }
            set {
                Set(() => IsShowMutiCheckList, ref __isShowMutiCheckList, value);
            }
        }

        public bool IsShowCheckBox {
            get { return __isShowCheckBox; }
            set {
                Set(() => IsShowCheckBox, ref __isShowCheckBox, value);
            }
        }

        public bool IsShowUC_COMP {
            get { return __isShowUC_COMP; }
            set {
                Set(() => IsShowUC_COMP, ref __isShowUC_COMP, value);
            }
        }

        public bool IsShowUC_AGENT {
            get { return __isShowUC_AGENT; }
            set {
                Set(() => IsShowUC_AGENT, ref __isShowUC_AGENT, value);
            }
        }

        public bool IsShowUC_AGENT_R {
            get { return __isShowUC_AGENT_R; }
            set {
                Set(() => IsShowUC_AGENT_R, ref __isShowUC_AGENT_R, value);
            }
        }

        public bool IsShowUC_AGENT_I {
            get { return __isShowUC_AGENT_I; }
            set {
                Set(() => IsShowUC_AGENT_I, ref __isShowUC_AGENT_I, value);
            }
        }

        public bool IsShowUC_LEVELSET {
            get { return __isShowUC_LEVELSET; }
            set {
                Set(() => IsShowUC_LEVELSET, ref __isShowUC_LEVELSET, value);
            }
        }

        public bool IsShowUC_DATE_P {
            get { return __isShowUC_DATE_P; }
            set {
                Set(() => IsShowUC_DATE_P, ref __isShowUC_DATE_P, value);
            }
        }
        public bool IsShowUC_DATE_IS {
            get { return __isShowUC_DATE_IS; }
            set {
                Set(() => IsShowUC_DATE_IS, ref __isShowUC_DATE_IS, value);
            }
        }

        public bool IsShowUC_DATE_DR {
            get { return __isShowUC_DATE_DR; }
            set {
                Set(() => IsShowUC_DATE_DR, ref __isShowUC_DATE_DR, value);
            }
        }
        public bool IsShowUC_DATE {
            get { return __isShowUC_DATE; }
            set {
                Set(() => IsShowUC_DATE, ref __isShowUC_DATE, value);
            }
        }

        public bool IsShowUC_DEPSEARCH {
            get { return __isShowUC_DEPSEARCH; }
            set {
                Set(() => IsShowUC_DEPSEARCH, ref __isShowUC_DEPSEARCH, value);
            }
        }

        public bool IsShowRbtUC_DATE {
            get { return __isShowRbtUC_DATE; }
            set {
                Set(() => IsShowRbtUC_DATE, ref __isShowRbtUC_DATE, value);
            }
        }

        public bool IsShowUC_DATE_S {
            get { return __isShowUC_DATE_S; }
            set {
                Set(() => IsShowUC_DATE_S, ref __isShowUC_DATE_S, value);
            }
        }

        public bool IsShowRbtUC_DATE_S {
            get { return __isShowRbtUC_DATE_S; }
            set {
                Set(() => IsShowRbtUC_DATE_S, ref __isShowRbtUC_DATE_S, value);
            }
        }

        public bool IsShowUCIntRange {
            get { return __isShowUCIntRange; }
            set {
                Set(() => IsShowUCIntRange, ref __isShowUCIntRange, value);
            }
        }

        public bool IsShowUC_CUST {
            get { return __isShowUC_CUST; }
            set {
                Set(() => IsShowUC_CUST, ref __isShowUC_CUST, value);
            }
        }

        public bool IsShowUC_FXRATE {
            get { return __isShowUC_FXRATE; }
            set {
                Set(() => IsShowUC_FXRATE, ref __isShowUC_FXRATE, value);
            }
        }
        public bool IsShowUC_LABEL {
            get { return __isShowUC_LABEL; }
            set {
                Set(() => IsShowUC_LABEL, ref __isShowUC_LABEL, value);
            }
        }

        public bool IsShowUC_DEPT {
            get { return __isShowUC_DEPT; }
            set {
                Set(() => IsShowUC_DEPT, ref __isShowUC_DEPT, value);
            }
        }

        public bool IsShowUC_QUE {
            get { return __isShowUC_QUE; }
            set {
                Set(() => IsShowUC_QUE, ref __isShowUC_QUE, value);
            }
        }

        public bool IsShowSearchPanelVM {
            get { return __IsShowSearchPanelVM; }
            set {
                Set(() => IsShowSearchPanelVM, ref __IsShowSearchPanelVM, value);
            }
        }

        public bool IsSelected {
            get { return __isSelected; }
            set {
                Set(() => IsSelected, ref __isSelected, value);
            }
        }

        private bool _IsExpanded = true;
        public bool IsExpanded {
            get { return _IsExpanded; }
            set {
                // Set(() => IsExpanded, ref _IsExpanded, value);
                if (!string.IsNullOrEmpty(__SearchText)) {
                    __SearchText = "";
                    RaisePropertyChanged("SearchText");
                }

                SetExpended(false, value);
            }
        }
        #endregion "bool use for Visibility"

        #region "bool use for IsChecked"
        public bool IsCheckDATE_P {
            get { return __isCheckDATE_P; }
            set {
                Set(() => IsCheckDATE_P, ref __isCheckDATE_P, value);
                if (UcDateTimePeriodVM != null) UcDateTimePeriodVM.wIsEnabled = value;
            }
        }

        public bool IsCheckDATE_S {
            get { return __isCheckDATE_S; }
            set {
                Set(() => IsCheckDATE_S, ref __isCheckDATE_S, value);
                if (UcRbtDateShiftVM != null) UcRbtDateShiftVM.wIsEnabled = value;
            }
        }

        public bool IsCheckDATE {
            get { return __isCheckDATE; }
            set {
                Set(() => IsCheckDATE, ref __isCheckDATE, value);
                if (UcRbtDateVM != null) UcRbtDateVM.wIsEnabled = value;
            }
        }
        #endregion

        #endregion getters and setters

        #region private functions

        private void InintData() {
            __isSelected = false;
            __listBoxList = new List<ListBox>();
            __reportList = new ObservableCollection<GetReportListResult>();
            __reportGroupList = new ObservableCollection<ReportSysGroupModel>();
            __paramList = new List<GetParamListResult>();
            __insertTextBoxs = new ObservableCollection<InsertTextBox>();
            __insertDatePicker = new ObservableCollection<InsertDatePicker>();
            __insertComboBox = new ObservableCollection<InsertComboBox>();
            __insertListBox = new ObservableCollection<InsertListBox>();
            __insertMutiListBox = new ObservableCollection<InsertListBox>();
            __insertMutiCheckList = new ObservableCollection<InsertListBox>();
            __insertCheckBox = new ObservableCollection<InsertCheckBox>();
            __insertDate = new ObservableCollection<InsertDate>();
            __insertUcDateTimePeriodList = new ObservableCollection<InsertUcDateTimePeriodVM>();
            __insertUcIntRangeList = new ObservableCollection<InsertUcIntRangeVM>();
            __cbSource = new List<Option>();
            __crtFunCd = String.Empty;
            ResetVisibility();
        }

        private void ResetVisibility() {
            IsShowTextBox = false;
            InsertTextBoxs.Clear();

            IsShowDatePicker = false;
            InsertDatePickers.Clear();

            IsShowComboBox = false;
            InsertComboBoxs.Clear();

            IsShowListBox = false;
            InsertListBoxs.Clear();

            IsShowMutiListBox = false;
            InsertMutiListBoxs.Clear();

            IsShowMutiCheckList = false;
            InsertMutiCheckList.Clear();

            IsShowCheckBox = false;
            InsertCheckBoxs.Clear();

            IsShowUC_DATE = false;
            InsertDates.Clear();

            IsShowUC_COMP = false;
            IsShowUC_AGENT = false;
            IsShowUC_AGENT_I = false;
            IsShowUC_LEVELSET = false;
            IsShowUC_DATE_P = false;
            IsShowUC_DATE_IS = false;
            IsShowUC_DATE_DR = false;
            InsertUcDateTimePeriodList.Clear();
            InsertUcIntRangeList.Clear();
            IsShowUC_DEPSEARCH = false;
            IsShowRbtUC_DATE = false;
            IsShowRbtUC_DATE_S = false;
            IsCheckDATE = false;
            IsCheckDATE_S = false;
            IsCheckDATE_P = false;
            IsShowUCIntRange = false;
            IsShowUC_CUST = false;
            IsShowUC_FXRATE = false;
            IsShowUC_LABEL = false;
            IsShowUC_DEPT = false;
            IsShowUC_QUE = false;
            IsShowSearchPanelVM = false;

            UcCompanyVM = null;
            UcAgentCdVM = null;
            UcAgentCd_I_VM = null;
            UcLevelSetVM = null;
            UcDateTimePeriodVM = null;
            UcRbtDateVM = null;
            UcRbtDateShiftVM = null;
            UcDepSearchVM = null;
            UcCustVM = null;
            UcAgentSummaryLabelVM = null;
            UcDepartmentVM = null;
            UcQuestionnaireVM = null;
            _spvm = null;

        }

        private void SetButtonExpendedProperty(bool? pIsExpended = null) {
            bool _isOnlySetButtonExpended = true;
            SetExpended(_isOnlySetButtonExpended);
        }

        private void SetExpended(bool pIsOnlySetButtonExpended = false, bool? pIsExpended = null) {
            if (ReportGroupList == null || ReportGroupList.Count() == 0) {
                return;
            }

            int _isExpandedCnt = ReportGroupList.Where(s => s.Group.IsExpanded == true).Count();
            bool _tmpIsExpanded = (_isExpandedCnt > 0) ? false : true;
            if (!pIsOnlySetButtonExpended) {
                foreach (var item in ReportGroupList) {
                    item.Group.IsExpanded = _tmpIsExpanded;
                    foreach (var subItem in item.ItemList) {
                        ((GetReportListResult)subItem).IsExpanded = _tmpIsExpanded;
                    }
                    item.ItemList.Filter = null;
                    item.ItemList.Refresh();
                }
            } else {
                _tmpIsExpanded = !_tmpIsExpanded;
            }
            _IsExpanded = _tmpIsExpanded;
            RaisePropertyChanged("IsExpanded");

        }


        private void OnSelectedItemChanged(GetReportListResult pSelectedItem) {
            if (pSelectedItem != null) {
                ResetVisibility();
                //左邊菜單選擇的functionCode
                FunctionCd = pSelectedItem.wFunctionCd;
                IsShowTitle = true;
                Set_CommandEnable(CommandLst.PrintCommand, ConstantString.CHECKBOXVALUE_Y.Equals(pSelectedItem.wCanPrint));
                Set_CommandEnable(CommandLst.ExportCommand, ConstantString.CHECKBOXVALUE_Y.Equals(pSelectedItem.wCanExport));
                //async 從db取得Data & 將Data加載頁面參數
                LoadParamData(pSelectedItem.wFunctionCd);

                //用了幾個ListBox，將其它系統的Listbox Un Select(不同系統：轉碼系統，會計系統)
                UnSelectOtherListBox(pSelectedItem);
            } else {
                //剛打開Report，還沒選擇報表時，右邊清空.
                ResetVisibility();
                FunctionCd = "";
                Set_CommandEnable(CommandLst.PrintCommand, false);
                Set_CommandEnable(CommandLst.ExportCommand, false);
                CurTitleName = Lang.statusPlsSelect + Lang.txtReport;
            }


        }
        /// <summary>
        ///用了幾個ListBox，將其它系統的Listbox Un Select(不同系統：轉碼系統，會計系統)
        /// </summary>
        /// <param name="pSelectedItem"></param>
        private void UnSelectOtherListBox(GetReportListResult pSelectedItem) {
            if (pSelectedItem != null && __lastSysGroup != pSelectedItem.SysGroup && __listBoxList.Count > 1) {
                foreach (var item in __listBoxList) {
                    if (item.SelectedItem != null && (item.Tag ?? "").ToString() != pSelectedItem.SysGroup) {
                        item.SelectedIndex = -1;
                    }
                }
                __lastSysGroup = pSelectedItem.SysGroup;

            }
        }

        private void OnGroupItemRightCommand() {
            IsToggleClicked = !IsToggleClicked;
        }

        private void OnScrollViewerLoadedCommand(object pObject) {
            if (pObject is ScrollViewer) {
                __scrollViewer = pObject as ScrollViewer;

            }
        }


        private void OnListBoxLoadedCommand(object pObject) {
            if (pObject is ListBox) {
                ListBox _item = pObject as ListBox;
                if (_item != null && !__listBoxList.Contains(_item)) {
                    __listBoxList.Add(_item);
                }

            }
        }

        private void OnSearchReportCommand(string pReportName) {
            __scrollViewer.ScrollToTop();
            __searchReportName = pReportName;
            for (int i = 0; i < ReportGroupList.Count(); i++) {
                var item = ReportGroupList[i];
                item.Group.IsExpanded = (string.IsNullOrEmpty(__searchReportName) && i > 0) ? false : true;
                item.ItemList.Filter = FilterResults;
                item.ItemList.Refresh();
            }

        }

        private void OnSelectReportCommand() {
            //Select First 
            if (ReportGroupList != null && ReportGroupList.Count > 0) {
                ReportSysGroupModel _selectGroup = ReportGroupList.Where(s => s.ItemList.Cast<object>().Count() > 0).FirstOrDefault();
                if (_selectGroup == null) {
                    SelectedItemResult = null;
                } else {
                    _selectGroup.ItemList.MoveCurrentToFirst();
                    SelectedItemResult = (GetReportListResult)_selectGroup.ItemList.CurrentItem;

                }

            }
        }

        private void OnResetReportCommand() {
            SearchText = "";
            OnSearchReportCommand(SearchText);
        }
        private string __searchReportName;
        private bool FilterResults(object obj) {
            //match items here with your TextBox value.. obj is an item from the list   
            __searchReportName = (__searchReportName ?? "").Trim();
            if (obj is GetReportListResult) {
                GetReportListResult _obj = obj as GetReportListResult;
                if (_obj == null) {
                    return true;
                }
                if (string.IsNullOrEmpty(__searchReportName)) {
                    _obj.IsExpanded = false;
                    return true;
                } else {
                    if (_obj.Title.ToUpper().Contains(__searchReportName.ToUpper())) {
                        _obj.IsExpanded = true;
                        return true;
                    }
                }

            }
            return false;
        }
        private void OnListBoxPreviewMouseWheelCommand(object e) {
            if (__scrollViewer != null && e is System.Windows.Input.MouseWheelEventArgs) {
                __scrollViewer.ScrollToVerticalOffset(__scrollViewer.VerticalOffset - (double)((System.Windows.Input.MouseWheelEventArgs)e).Delta);
            }


        }

        private async void LoadRptData() {
            try {
                bool _isIncludeAccouting = false;
                bool _isIncludeOperate = false;
                List<GetReportGrpListResult> _groupList = new List<GetReportGrpListResult>();
                GetReportGrpListRp _grpRp = await __repository.GetReportGrpList();
                if (_grpRp.msg == "OK") {
                    if (_grpRp.mLst != null) {
                        _groupList = new List<GetReportGrpListResult>(_grpRp.mLst);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grpRp.msg);
                }

                GetReportListRp _rp = await __repository.GetReportList();
                if (_rp.msg == "OK") {
                    List<GetReportListResult> _rtn = null;
                    if (_rp.mLst != null)
                        _rtn = _rp.mLst.ToList();

                    if (_rtn != null) {
                        foreach (var _item in _rtn) {
                            _item.Title = Utils.GetLangByKey("type" + _item.wFunctionCd + "_Report");
                        }



                        ReportItems = new ObservableCollection<GetReportListResult>(_rtn);
                        ObservableCollection<ReportSysGroupModel> _reportGroupList = new ObservableCollection<ReportSysGroupModel>();
                        IEnumerable<GetReportGrpListResult> _sysGroup = _groupList.Where(s => s.wParentCd == "REPORT" && s.wFunctionCd.EndsWith("_SYSRPT")).OrderBy(s => s.wSort);

                        foreach (GetReportGrpListResult _sys in _sysGroup) {
                            List<GetReportListResult> _itemList = new List<GetReportListResult>();
                            List<GetReportGrpListResult> _subGrpItemList = _groupList.Where(s => s.wParentCd == _sys.wFunctionCd).ToList();
                            foreach (var item in _subGrpItemList) {
                                _itemList.AddRange(ReportItems.Where(s => s.wParentCd == item.wFunctionCd).ToList());
                            }
                            if (_itemList.Count() > 0) {
                                _itemList.ForEach(s => s.SysGroup = _sys.wFunctionCd);
                                _sys.Title = Utils.GetLangByKey("type" + _sys.wFunctionCd + "_Core");
                                ICollectionView _subList = CollectionViewSource.GetDefaultView(_itemList);
                                _subList.GroupDescriptions.Add(new PropertyGroupDescription("wParentCd"));
                                _reportGroupList.Add(new ReportSysGroupModel() { Group = _sys, ItemList = _subList });

                                if (_sys.wFunctionCd == "ACCOUNTING_SYSRPT") {
                                    _isIncludeAccouting = true;
                                } else if (_sys.wFunctionCd == "OPERATE_SYSRPT") {//營運公司上\下數報表的 公司列表需要從RollsMary_Operate獲取數據
                                    _isIncludeOperate = true;
                                }
                            }


                        }

                        ReportGroupList = new ObservableCollection<ReportSysGroupModel>(_reportGroupList);
                        ICollectionView _source = CollectionViewSource.GetDefaultView(ReportItems);


                        //剛打開報表時，默認不選中某個報表
                        //SelectedItemResult = null;
                        // 默认展开第一项
                        if (ReportGroupList != null && ReportGroupList.Count > 0) {
                            ReportGroupList[0].Group.IsExpanded = true;
                            ReportGroupList[0].ItemList.MoveCurrentToFirst();
                            //((GetReportListResult)ReportGroupList[0].ItemList.CurrentItem).IsExpanded = true;
                        }
                    }

                    if (_isIncludeAccouting) {
                        try {
                            GetReportAccountingOptLstRp _optListRp = await __repository.GetReportAccountingOptLst();
                            if (_optListRp.msg == "OK") {
                                List<OptionList> _optList = new List<OptionList>();
                                if (_optListRp.mLst != null && _optListRp.mLst.Count() > 0) {
                                    _optListRp.mLst.ToList().ForEach(s => _optList.Add(new OptionList() { Type = s.wType, Key = s.wKey, Title = s.wValue }));
                                }

                                SysInfo.ReportAccountingOptLst = _optList;
                            } else {
                                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _optListRp.msg);
                            }
                        } catch (Exception) {
                            SysInfo.ReportAccountingOptLst = new List<OptionList>();
                        }

                    }

                    if (_isIncludeOperate) {

                        try {
                            OPDB_GetReportOperateCompOptLst_REPORTRp _optListRp = await __repository.OPDB_GetReportOperateCompOptLst_REPORT();

                            if (_optListRp.msg == "OK") {
                                List<OptionList> _optList = new List<OptionList>();
                                if (_optListRp.mLst != null && _optListRp.mLst.Count() > 0) {
                                    _optListRp.mLst.Where(p => p.wLangField == SysInfo.LANGUAGE).OrderBy(o => o.wSeqNoField).ToList().ForEach(s => _optList.Add(new OptionList() { Type = s.wTypeField, Key = s.wCodeField, Title = s.wTitleField }));
                                }
                                SysInfo.ReportOperateCompOptLst = _optList;
                            } else {
                                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _optListRp.msg);
                            }
                        } catch (Exception) {
                            SysInfo.ReportOperateCompOptLst = new List<OptionList>();
                        }

                    }
                    try {
                        GetRptGiftTicketLstRp _optListRp = await __repository.GetRptGiftTicketLst();
                        if (_optListRp.msg == "OK") {
                            List<OptionList> _optList = new List<OptionList>();
                            if (_optListRp.wLst != null && _optListRp.wLst.Count() > 0) {
                                _optListRp.wLst.ToList().ForEach(s => _optList.Add(new OptionList() { Key = s.RowID.ToString(), Title = s.Name }));
                            }

                            SysInfo.RptGiftTicketLst = _optList;
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _optListRp.msg);
                        }
                    } catch (Exception) {
                        SysInfo.ReportAccountingOptLst = new List<OptionList>();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception _ex) {
                LogFatal(_ex.Message);
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }

        }
        /// <summary>
        /// async 從db取得Data & 將Data加載頁面參數
        /// </summary>
        /// <param name="pFunctionCd">需要Load的functionCode</param>
        private async void LoadParamData(string pFunctionCd) {
            try {
                this.IsBusy = true;
                //async 從db取得數據   
                GetParamListRp _rp = await __repository.GetParamList(pFunctionCd);
                //Fix Click多次的數據與選擇不一致的問題
                //FunctionCd =左邊選擇的，pFunctionCd=Get的數據,  一致才加載頁面&初始Report code, Title
                if (FunctionCd == pFunctionCd) {
                    //__crtFunCd為Report匯出引用的Code
                    __crtFunCd = pFunctionCd;
                    // 加Title  
                    CurTitleName = Utils.GetLangByKey("type" + __crtFunCd + "_Report");
                    __paramList = new List<GetParamListResult>();
                    //清空右邊的頁面
                    ResetVisibility();

                    //真正加載頁面參數
                    if (_rp.msg == "OK") {
                        if (_rp.mLst != null && _rp.mLst.Any()) {
                            __paramList = _rp.mLst.ToList();
                            SetDICJ(pFunctionCd, __paramList);
                            SetTelB(pFunctionCd, __paramList);
                            IsSelected = true;
                            if (__paramList.Count(x => x.wLabelName.Equals("txtWithHiddenPlay")) > 0) {//OP#44929,保密玩
                                if (!Check_RoleFunction("SHOWHIDDENPLAY", "REPORT") && !Check_RoleFunction("SHOWHIDDENPLAY", pFunctionCd)) {
                                    __paramList = __paramList.Where(x => x.wLabelName != "txtWithHiddenPlay").ToList();//remove checkbox when no auth
                                }
                            }

                            foreach (var _item in __paramList) {
                                ParamType _tmpType = Utils.ParseEnum<ParamType>(_item.wParamType);
                                switch (_tmpType) {
                                    case ParamType.TEXTBOX:
                                        InsertTextBoxs.Add(new InsertTextBox() {
                                            wDesc = string.IsNullOrWhiteSpace(_item.wDesc) ? null : string.Format("({0})", _item.wDesc),
                                            wParamName = _item.wParamName,
                                            wTextBlock = string.IsNullOrWhiteSpace(_item.wLabelName) ? String.Empty : Utils.GetLangByKey(_item.wLabelName),
                                            wInputValidation = _item.wInputValidation
                                        });
                                        IsShowTextBox = true;
                                        break;
                                    case ParamType.DATEPICKER:
                                        InsertDatePickers.Add(new InsertDatePicker() {
                                            wDesc = string.IsNullOrWhiteSpace(_item.wDesc) ? String.Empty : string.Format("({0})", _item.wDesc),
                                            wParamName = _item.wParamName,
                                            wTextBlock = string.IsNullOrWhiteSpace(_item.wLabelName) ? String.Empty : Utils.GetLangByKey(_item.wLabelName),
                                            wDate = DateTime.Now
                                        });
                                        IsShowDatePicker = true;
                                        break;
                                    case ParamType.COMBOBOX:
                                        InsertComboBoxs.Add(new InsertComboBox() {
                                            wDesc = string.IsNullOrWhiteSpace(_item.wDesc) ? String.Empty : string.Format("({0})", _item.wDesc),
                                            wParamName = _item.wParamName,
                                            wTextBlock = string.IsNullOrWhiteSpace(_item.wLabelName) ? String.Empty : Utils.GetLangByKey(_item.wLabelName),
                                            wComboBoxOption = GetOptions(_item.wHasAllOption.ToString(), _item.wSource)
                                        });
                                        IsShowComboBox = true;

                                        // VIP飯局/約會/應酬報表
                                        if (pFunctionCd == "VIPCONTACTTRANRPT") {
                                            if (_item.wParamName == "pFollowDeptCd={0}") {
                                                var _dept = InsertComboBoxs.FirstOrDefault(x => x.wParamName == "pFollowDeptCd={0}");
                                                _dept.wSelectIndex = _dept.wComboBoxOption.FindIndex(x => x.Key == "HOUSEKEEPER");
                                            }
                                        }



                                        if (pFunctionCd == "POKERMTHWINLOSSRPT" || pFunctionCd == "POKERAGENTROLLANDWINLOSSRPT" || pFunctionCd == "POKERAGENTTOTALROLLING") {
                                            if (_item.wParamName == "pCurrCode={0}") {
                                                var _currCodeLst = InsertComboBoxs.FirstOrDefault(x => x.wParamName == "pCurrCode={0}");
                                                _currCodeLst.wSelectIndex = _currCodeLst.wComboBoxOption.FindIndex(x => x.Key == "HKD");
                                            }
                                        }

                                        break;
                                    case ParamType.LISTBOX:
                                        //2019-07-19 TELB = TRUE時, 不顯示[所有, 非海外團, 海外團]
                                        //包括1.轉碼總數表  2.轉碼細數表, 3.轉碼細數列表  4.轉碼日報表
                                        if (SysInfo.IsTelB) {
                                            if (_item.wParamName == "pShowTour={0}") {
                                                if (_item.wFunctionCd == "ROLLING1RPT" || _item.wFunctionCd == "ROLLING2RPT" || _item.wFunctionCd == "ROLLING2RPT_DICJ" || _item.wFunctionCd == "RROLLINGLISTDTLRPT" || _item.wFunctionCd == "RROLLINGDAILYRPT") {
                                                    continue;
                                                }

                                            }

                                            if (_item.wParamName == "pPenaltyType={0}") {
                                                continue;
                                            }

                                            if (_item.wParamName == "pMType={0}") {
                                                continue;
                                            }
                                        }

                                        InsertListBoxs.Add(new InsertListBox() {
                                            wDesc = string.IsNullOrWhiteSpace(_item.wDesc) ? String.Empty : string.Format("({0})", _item.wDesc),
                                            wParamName = _item.wParamName,
                                            wTextBlock = string.IsNullOrWhiteSpace(_item.wLabelName) ? String.Empty : Utils.GetLangByKey(_item.wLabelName),
                                            wListBoxOption = GetOptions(_item.wHasAllOption.ToString(), _item.wSource)
                                        });
                                        IsShowListBox = true;
                                        break;
                                    case ParamType.MLISTBOX:
                                        InsertMutiListBoxs.Add(new InsertListBox() {
                                            wSelectIndex = -1,
                                            wDesc = string.IsNullOrWhiteSpace(_item.wDesc) ? String.Empty : string.Format("({0})", _item.wDesc),
                                            wParamName = _item.wParamName,
                                            wTextBlock = string.IsNullOrWhiteSpace(_item.wLabelName) ? String.Empty : Utils.GetLangByKey(_item.wLabelName),
                                            wListBoxOption = GetOptions(_item.wHasAllOption.ToString(), _item.wSource)
                                        });
                                        IsShowMutiListBox = true;

                                        // VIP飯局/約會/應酬報表
                                        if (pFunctionCd == "VIPCONTACTTRANRPT") {
                                            if (_item.wParamName == "pCategoryCd={0}") {
                                                var _ColdCall = InsertMutiListBoxs.FirstOrDefault(x => x.wParamName == "pCategoryCd={0}")?.wListBoxOption.FirstOrDefault(x => x.Key == "09");
                                                if (_ColdCall != null) {
                                                    _ColdCall.PropertyChanged += (sender, e) => {
                                                        if (e.PropertyName == "IsSelected") {
                                                            var _op = sender as Option;
                                                            var _subCategory = InsertMutiListBoxs.FirstOrDefault(x => x.wParamName == "pSubCategoryCd={0}");
                                                            if (_subCategory != null) {
                                                                _subCategory.wIsVisible = _op.IsSelected;
                                                                _subCategory.wSelectIndex = -1;
                                                            }
                                                        }
                                                    };
                                                }
                                            } else if (_item.wParamName == "pSubCategoryCd={0}") {
                                                InsertMutiListBoxs.First(x => x.wParamName == "pSubCategoryCd={0}").wIsVisible = false;
                                            }
                                        }

                                        break;
                                    case ParamType.MCHECKLIST:
                                        InsertMutiListBoxs.Add(new InsertListBox() {
                                            wDesc = string.IsNullOrWhiteSpace(_item.wDesc) ? String.Empty : string.Format("({0})", _item.wDesc),
                                            wParamName = _item.wParamName,
                                            wTextBlock = string.IsNullOrWhiteSpace(_item.wLabelName) ? String.Empty : Utils.GetLangByKey(_item.wLabelName),
                                            wListBoxOption = GetOptions(_item.wHasAllOption.ToString(), _item.wSource)
                                        });

                                        IsShowMutiListBox = true;
                                        break;
                                    case ParamType.CHECKBOX:
                                        InsertCheckBoxs.Add(new InsertCheckBox() {
                                            wDesc = string.IsNullOrWhiteSpace(_item.wDesc) ? String.Empty : string.Format("({0})", _item.wDesc),
                                            wParamName = _item.wParamName,
                                            wTextBlock = string.IsNullOrWhiteSpace(_item.wLabelName) ? String.Empty : Utils.GetLangByKey(_item.wLabelName)
                                        });
                                        IsShowCheckBox = true;
                                        break;
                                    case ParamType.UC_CAGE:
                                        InsertComboBoxs.Add(new InsertComboBox() {
                                            wDesc = string.IsNullOrWhiteSpace(_item.wDesc) ? String.Empty : string.Format("({0})", _item.wDesc),
                                            wParamName = _item.wParamName,
                                            wTextBlock = string.IsNullOrWhiteSpace(_item.wLabelName) ? String.Empty : Utils.GetLangByKey(_item.wLabelName),
                                            wComboBoxOption = GetOptions(_item.wHasAllOption.ToString(), _item.wSource)
                                        });
                                        IsShowComboBox = true;
                                        break;
                                    case ParamType.UC_COMP_L:
                                    case ParamType.UC_COMP_D:
                                    case ParamType.UC_DISTIC:
                                        bool _isShowDropDownComp = _tmpType.Equals(ParamType.UC_COMP_D);
                                        string[] _reportShowCurrCodeFilter = new string[6] { "ROLLING1RPT", "ROLLING2RPT", "ROLLING2RPT_DICJ", "RROLLINGLISTDTLRPT", "RROLLINGDAILYRPT", "RBUSINESSRPT" };
                                        string[] _reportShowFilter = new string[5] { "ROLLING1RPT", "ROLLING2RPT", "ROLLING2RPT_DICJ", "RROLLINGLISTDTLRPT", "RROLLINGDAILYRPT" };
                                        string[] _reportNotShowAllLocationFilter = new string[1] { "RACCOUNTRATEDIFFREPORT" };
                                        string[] _reportLocationSelectedAll = new string[1] { "RMDCONTACTNOTESRPT" };
                                        bool _showUcCompanyCurrCodeFilter = _reportShowCurrCodeFilter.Contains(pFunctionCd);
                                        bool _showUcCompanyAdvFilter = _reportShowFilter.Contains(pFunctionCd);
                                        bool _showUcCompanyAllLocFilter = !_reportNotShowAllLocationFilter.Contains(pFunctionCd);
                                        bool _isLocationSelectedAll = _reportLocationSelectedAll.Contains(pFunctionCd);
                                        if (UcCompanyVM == null) {

                                            if (pFunctionCd == "RCOMPWINLOSSROLLINGRPT") {
                                                UcCompanyVM = new UcCompanyViewModel() {
                                                    // Default All 
                                                    wCageCodeIn = "",
                                                    wLocation = "",
                                                    IsShowComp = false,
                                                    IsShowCage = !_tmpType.Equals(ParamType.UC_DISTIC),
                                                    IsShowDropDownComp = _isShowDropDownComp,
                                                    IsShowAllLocation = _showUcCompanyAllLocFilter,
                                                    IsShowCurrCode = _showUcCompanyCurrCodeFilter,
                                                    IsShowChipCode = _showUcCompanyAdvFilter,
                                                    IsShowChipType = _showUcCompanyAdvFilter,
                                                    IsShowPlayType = _showUcCompanyAdvFilter,
                                                    IsShowDoubleIdentity = _showUcCompanyAdvFilter
                                                };
                                            } else {
                                                UcCompanyVM = new UcCompanyViewModel() {
                                                    IsShowComp = false,
                                                    IsShowCage = !_tmpType.Equals(ParamType.UC_DISTIC),
                                                    IsShowDropDownComp = _isShowDropDownComp,
                                                    IsShowAllLocation = _showUcCompanyAllLocFilter,
                                                    IsShowCurrCode = _showUcCompanyCurrCodeFilter,
                                                    IsShowChipCode = _showUcCompanyAdvFilter,
                                                    IsShowChipType = LoginInfo.wIsDICJ ? false : _showUcCompanyAdvFilter,
                                                    IsShowPlayType = LoginInfo.wIsDICJ ? false : _showUcCompanyAdvFilter,
                                                    IsShowDoubleIdentity = LoginInfo.wIsDICJ ? false : _showUcCompanyAdvFilter
                                                };
                                                if (_isLocationSelectedAll) {
                                                    UcCompanyVM.wLocation = "";
                                                }

                                                if (pFunctionCd == "VIPROllTRANINTOUCHMANAGEMENTRPT") {
                                                    UcCompanyVM.wLocationText = Utils.GetLangByKey(_item.wLabelName).Split('|')[0];
                                                    UcCompanyVM.wCompanyText = Utils.GetLangByKey(_item.wLabelName).Split('|')[1];
                                                }
                                                //DICJ Set Default Value
                                                if (LoginInfo.wIsDICJ) {
                                                    UcCompanyVM.wChipCode = "HKD";
                                                }
                                            }
                                        }
                                        IsShowUC_COMP = true;
                                        break;
                                    case ParamType.UC_AGENT:
                                        if (UcAgentCdVM == null) UcAgentCdVM = new UcAgentViewModel() { wAgentCodeText = Utils.GetLangByKey(_item.wLabelName) };
                                        ///2021-02-26, OP#42671, 戶口卡消費及部門功能解除不活躍限制 -- Add"RAGENTLEVELLSTRPT"
                                        if (pFunctionCd == "RMDWINLOSSRPTV2" || pFunctionCd == "RMDWINLOSSRPTV3" || pFunctionCd == "RMDWINLOSSRPTV4" || pFunctionCd == "RMDWINLOSSRPTV5" || pFunctionCd == "AGENTSTATUSRPT" || pFunctionCd == "RAGENTLEVELLSTRPT") {
                                            UcAgentCdVM.IncludeTerminate = "Y";
                                        }
                                        IsShowUC_AGENT = true;
                                        break;
                                    case ParamType.UC_AGENT_R:
                                        if (UcAgentCdVM == null) UcAgentCdVM = new UcAgentViewModel() { wAgentCodeText = Utils.GetLangByKey(_item.wLabelName), VisCompRelate = System.Windows.Visibility.Visible };

                                        if (pFunctionCd == "RMARKERRPT") {
                                            UcAgentCdVM.IncludeTerminate = "Y";
                                        }
                                        IsShowUC_AGENT = true;
                                        break;
                                    case ParamType.UC_AGENT_I:
                                        if (UcAgentCd_I_VM == null) UcAgentCd_I_VM = new UcAgentViewModel() { wAgentCodeText = Utils.GetLangByKey(_item.wLabelName) };
                                        IsShowUC_AGENT_I = true;
                                        break;

                                    case ParamType.UC_LVLSET:
                                        //if (UcLevelSetVM == null) UcLevelSetVM = new UcLevelSetViewModel();
                                        if (UcLevelSetVM == null) UcLevelSetVM = new UcLevelSetViewModel() { IsReport = true, IsRpt_Share_Level = Check_RoleFunction("RPT_SHARE_LEVEL", __crtFunCd) };
                                        IsShowUC_LEVELSET = true;
                                        break;
                                    case ParamType.UC_DATE_DR:
                                        InsertUcDateTimePeriodList.Add(new InsertUcDateTimePeriodVM() {
                                            wDesc = string.IsNullOrWhiteSpace(_item.wDesc) ? String.Empty : string.Format("({0})", _item.wDesc),
                                            wParamName = _item.wParamName,
                                            UcDateTimePeriodVM = new UcDateTimePeriodViewModel() {
                                                IsShowDateShift = false,
                                                IsShowTime = false,
                                                HasAllCompShift = _item.wHasAllOption.ToString().Equals(ConstantString.CHECKBOXVALUE_Y),
                                                wIsEnabled = true,
                                                txtDate = Utils.GetLangByKey(_item.wLabelName)
                                            }
                                        });
                                        IsShowUC_DATE_DR = true;
                                        break;
                                    case ParamType.UC_DATE_P:
                                    case ParamType.UC_DATE_PT:
                                    case ParamType.UC_DATE_PD:
                                        bool _isShowDateShift = _tmpType.Equals(ParamType.UC_DATE_P) || _tmpType.Equals(ParamType.UC_DATE_PD);
                                        bool _isShowTime = _tmpType.Equals(ParamType.UC_DATE_P);
                                        if (UcDateTimePeriodVM == null) {
                                            UcDateTimePeriodVM = new UcDateTimePeriodViewModel() {
                                                IsShowDateShift = _isShowDateShift,
                                                IsShowTime = _isShowTime,
                                                HasAllCompShift = _item.wHasAllOption.ToString().Equals(ConstantString.CHECKBOXVALUE_Y),
                                                wIsEnabled = true,
                                                ShowToDate = false,
                                            };

                                            if (_item.wInputValidation != "NoShowTDate")
                                                UcDateTimePeriodVM.ShowToDate = _item.wParamName.Contains("TDate");

                                            if (!_isShowDateShift) {
                                                UcDateTimePeriodVM.wFmDate = DateTime.Now.Date.AddDays((DateTime.Now.Day * -1) + 1);
                                                UcDateTimePeriodVM.txtDate = Utils.GetLangByKey(_item.wLabelName);
                                            }
                                            if (_tmpType.Equals(ParamType.UC_DATE_PD)) {
                                                //IsShowTime= false會去掉日期時間，加上這一句，再初始化日期
                                                UcDateTimePeriodVM.wDateShift = UcDateTimePeriodVM.wDateShift;
                                            }
                                        }
                                        if (pFunctionCd == "VIPROllTRANINTOUCHMANAGEMENTRPT") {
                                            UcDateTimePeriodVM.wFmDate = DateTime.Today;
                                            UcDateTimePeriodVM.wToDate = DateTime.Today;
                                        }
                                        IsShowUC_DATE_P = true;
                                        break;
                                    case ParamType.UC_DATE_IS:
                                        if (UcDateIssueTimePeriodVM == null)
                                            UcDateIssueTimePeriodVM = new UcDateTimePeriodViewModel() {
                                                IsShowDateShift = false,
                                                IsShowTime = false,
                                                HasAllCompShift = _item.wHasAllOption.ToString().Equals(ConstantString.CHECKBOXVALUE_Y),
                                                wIsEnabled = true,
                                                ShowToDate = false,
                                            };
                                        if (_item.wInputValidation != "NoShowTDate")
                                            UcDateIssueTimePeriodVM.ShowToDate = _item.wParamName.Contains("TDate");
                                        UcDateIssueTimePeriodVM.txtDate = Utils.GetLangByKey(_item.wLabelName);
                                        IsShowUC_DATE_IS = true;
                                        break;
                                    case ParamType.UC_DATE:
                                        InsertDates.Add(new InsertDate() {
                                            wDesc = string.IsNullOrWhiteSpace(_item.wDesc) ? String.Empty : string.Format("({0})", _item.wDesc),
                                            wParamName = _item.wParamName,
                                            UcDateVM = new UcDateViewModel() {
                                                IsShowYear = false,
                                                IsShowDate = false,
                                                IsShowYearMth = true,
                                                HasAllYearMthLst = _item.wHasAllOption.ToString().Equals(ConstantString.CHECKBOXVALUE_Y),
                                                wYearMthText = Utils.GetLangByKey(_item.wLabelName)
                                            }
                                        });
                                        IsShowUC_DATE = true;
                                        break;
                                    case ParamType.UC_DATE_R:
                                    case ParamType.UC_DATE_RA:
                                        _isShowDateShift = _tmpType.Equals(ParamType.UC_DATE_RA);
                                        if (UcDateTimePeriodVM == null) UcDateTimePeriodVM = new UcDateTimePeriodViewModel() { wIsEnabled = false, IsShowDateShift = _isShowDateShift, IsShowTime = _isShowDateShift };
                                        if (UcRbtDateVM == null)
                                            UcRbtDateVM = new UcDateViewModel() {
                                                IsShowYear = false,
                                                IsShowDate = false,
                                                IsShowYearMth = true,
                                                wIsEnabled = false
                                            };
                                        if (UcRbtDateShiftVM == null) UcRbtDateShiftVM = new UcDateShiftViewModel() { wIsEnabled = false };
                                        IsShowRbtUC_DATE_S = _tmpType.Equals(ParamType.UC_DATE_RA);
                                        if (IsShowRbtUC_DATE_S)
                                            IsCheckDATE_S = true;
                                        else
                                            IsCheckDATE = true;

                                        IsShowRbtUC_DATE = true;

                                        break;
                                    case ParamType.UC_DATE_SD:
                                        if (UcRbtDateShiftVM == null) UcRbtDateShiftVM = new UcDateShiftViewModel() { wIsEnabled = true };
                                        IsShowUC_DATE_S = _tmpType.Equals(ParamType.UC_DATE_SD);

                                        break;

                                    case ParamType.UC_DATE_YM:
                                        if (UcDateTimePeriodVM == null)
                                            UcDateTimePeriodVM = new UcDateTimePeriodViewModel() {
                                                ShowToDate = false,
                                                IsShowDateShift = false,
                                                IsShowTime = true,
                                                txtDate = Lang.wDateTime,
                                                wFmDate = DateTime.Today,
                                                wFmTime = DateTime.Today,
                                                txtRemark = string.Concat("(48", Lang.txtHours, Lang.txtWithin, ")")
                                            };
                                        if (UcRbtDateVM == null)
                                            UcRbtDateVM = new UcDateViewModel() {
                                                IsShowYear = false,
                                                IsShowDate = false,
                                                IsShowYearMth = true,
                                                wIsEnabled = false
                                            };
                                        IsShowRbtUC_DATE = true;
                                        IsCheckDATE_P = true;
                                        break;

                                    case ParamType.UC_DEPS_D:
                                    case ParamType.UC_DEPS_V:
                                        bool _isShowDay = _tmpType.Equals(ParamType.UC_DEPS_D);
                                        if (UcDepSearchVM == null) UcDepSearchVM = new UcDepositSearchViewModel() { IsShowDay = _isShowDay, IsShowVoucher = !_isShowDay, RptFunctionCd = pFunctionCd };
                                        IsShowUC_DEPSEARCH = true;
                                        break;
                                    case ParamType.UC_INT_RA:
                                        InsertUcIntRangeList.Add(new InsertUcIntRangeVM() {
                                            wDesc = string.IsNullOrWhiteSpace(_item.wDesc) ? String.Empty : string.Format("({0})", _item.wDesc),
                                            wParamName = _item.wParamName,
                                            UcIntRangeVM = new UcIntRangeViewModel() {
                                                IntRangeText = Utils.GetLangByKey(_item.wLabelName)
                                            }
                                        });
                                        IsShowUCIntRange = true;
                                        break;
                                    case ParamType.UC_CUST:
                                        if (pFunctionCd == "CHIPSTORE2RPT" || pFunctionCd == "CHIPSTORE1RPT" || pFunctionCd == "RCHIPTRANRPT") {
                                            if (UcCustVM == null)
                                                UcCustVM = new UcCustomerIDViewModel() {
                                                    wCustomerText = Utils.GetLangByKey(_item.wLabelName),
                                                };
                                            IsShowUC_CUST = true;
                                        }
                                        break;
                                    case ParamType.UC_FXRATE:
                                        if (UcMthEndFxRateVM == null) {
                                            UcMthEndFxRateVM = new UcMthEndFxRateViewModel() {
                                                //HasAllYearMthLst = true,
                                                wType = pFunctionCd == "RCOMPWINLOSSROLLINGRPT" ? MthEndFxRateType.MTH_END_SETTLE.ToString() : MthEndFxRateType.ACCT_WL.ToString(),
                                                wCurrCode = "HKD"
                                            };
                                        }
                                        IsShowUC_FXRATE = true;
                                        break;
                                    case ParamType.UC_LABEL:
                                        if (UcAgentSummaryLabelVM == null) {
                                            UcAgentSummaryLabelVM = new UcAgentLabelListViewModel();
                                            UcAgentSummaryLabelVM.SetLabels(Share.Global.OptionLst.AgentLabelLst.Options);
                                        }
                                        IsShowUC_LABEL = true;
                                        break;
                                    case ParamType.UC_LABEL_C:
                                        if (UcAgentSummaryLabelVM == null) {
                                            UcAgentSummaryLabelVM = new UcAgentLabelListViewModel();
                                            UcAgentSummaryLabelVM.SetLabels(Share.Global.OptionLst.AgentCreditLabelLst.Options);
                                        }
                                        IsShowUC_LABEL = true;
                                        break;
                                    case ParamType.UC_DEPT:
                                        if (UcDepartmentVM == null) {
                                            UcDepartmentVM = new UcDepartmentViewModel();
                                            if (pFunctionCd == "RMDBUSINESSRPT") {
                                                UcDepartmentVM.IsShowDepartment = false;
                                                UcDepartmentVM.IsShowTeamMember = false;
                                                UcDepartmentVM.SelectedDepartment = UcDepartmentVM.DepartmentResult.Where(d => d.Key == "DEVELOP").Single();
                                            } else if (pFunctionCd == "AGENTMDCONTACTNOTERPT") {
                                                UcDepartmentVM.IsShowTeamMember = false;
                                                UcDepartmentVM.SelectedDepartment = UcDepartmentVM.DepartmentResult.Where(d => d.Key == "DEVELOP").Single();
                                            } else if (pFunctionCd == "VIPROllTRANINTOUCHMANAGEMENTRPT") {
                                                UcDepartmentVM.IsShowDepartment = false;
                                                UcDepartmentVM.IsShowTeamMember = false;
                                                UcDepartmentVM.SelectedDepartment = UcDepartmentVM.DepartmentResult.Where(d => d.Key == "HOUSEKEEPER").Single();
                                                UcDepartmentVM.txtTeamText = Utils.GetLangByKey(_item.wLabelName);
                                            }
                                            IsShowUC_DEPT = true;
                                        }
                                        break;
                                    case ParamType.UC_QUE:
                                        if (UcQuestionnaireVM == null) {
                                            UcQuestionnaireVM = new UcQuestionnaireViewModel();
                                            IsShowUC_QUE = true;
                                        }
                                        break;
                                    case ParamType.UC_SEARCH:
                                        if (_spvm == null) {
                                            SearchPanelVM.ToString();
                                            IsShowSearchPanelVM = true;
                                        }
                                        break;
                                    default:
                                        break;
                                }

                            }
                            if (__insertCheckBox != null && __insertCheckBox.Count() > 0) {
                                foreach (var item in __insertCheckBox) {
                                    if (item.wParamName == "pIncludeInactiveAccount={0}") {
                                        item.PropertyChanged += Checked_PropertyChanged;
                                    }
                                }
                            }
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }

                    this.IsBusy = false;
                }
            } catch (Exception _ex) {
                LogFatal(_ex.Message);
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.IsBusy = false;
            }

        }

        private List<Option> GetOptions(string pHasAllOption, string pSource) {
            List<Option> _lst = null;
            try {
                if (string.IsNullOrWhiteSpace(pSource))
                    return _lst;



                OptionLstBase _op = null;
                Assembly _assembly = Assembly.GetExecutingAssembly();
                Type _Type;

                if (LoginInfo.wIsDICJ) {
                    string _tmpSource = pSource;
                    pSource += "_DICJ";
                    _Type = _assembly.GetType(pSource);
                    if (_Type == null) {
                        pSource = _tmpSource;
                    }
                }

                _Type = _assembly.GetType(pSource);

                _op = (OptionLstBase)Activator.CreateInstance(_Type);

                if (_op != null) {
                    _lst = _op.Options;
                    if (pHasAllOption.Equals(ConstantString.CHECKBOXVALUE_Y))
                        _lst = _op.OptionsAll;
                }
            } catch (Exception) {
                _lst = null;
            }
            return _lst;
        }

        private string GetUrlParamters() {
            string _strExtend = String.Empty;
            try {
                // LoginInfo.wCompShift == '\0' ? String.Empty : LoginInfo.wCompShift.ToString()
                //pParam = "pCompMainNo=" + LoginInfo.wCompNo.ToString() + "&" + pParam;
                if (__crtFunCd == "RIOUPENALTYSTARPT" || __crtFunCd == "rIOUPenaltyPreview" || __crtFunCd == "rSpecialIOUPenaltyPreview") {
                    string pShowSettleValue = "";
                    string pPenaltyType = "";
                    foreach (var _item in __paramList) {
                        if (_item.wParamName == "pShowSettle={0}") {
                            InsertListBox _listBox = InsertListBoxs.FirstOrDefault(p => p.wParamName == _item.wParamName);
                            if (_listBox != null) {
                                pShowSettleValue = _listBox.wSelectOption.Key;
                            }

                        }
                        if (_item.wParamName == "pPenaltyType={0}") {
                            if (SysInfo.IsTelB) {
                                pPenaltyType = "IOU";//2019-08-15 11:50:34 UE系統去掉pPenaltyType, pPenaltyType改爲IOU,否則報表出來會顯示營運的類型
                            } else {
                                InsertListBox _listBox = InsertListBoxs.FirstOrDefault(p => p.wParamName == _item.wParamName);
                                if (_listBox != null) {
                                    pPenaltyType = _listBox.wSelectOption.Key;
                                }
                            }


                        }
                    }
                    if (pShowSettleValue == "P") {
                        //2019-08-15 11:50:34 UE系統去掉pPenaltyType, pPenaltyType會爲NULL, 導致出不是rIOUPenaltyPreview
                        if (SysInfo.IsTelB) {
                            __crtFunCd = "rIOUPenaltyPreview";
                        } else {
                            __crtFunCd = pPenaltyType == "IOU" ? "rIOUPenaltyPreview" : "rSpecialIOUPenaltyPreview";
                        }

                    } else {
                        __crtFunCd = "RIOUPENALTYSTARPT";
                    }
                } else if (__crtFunCd == "RBUSINESSRPT") {
                    bool isSelectedAgentLevel = false;
                    foreach (var _item in __paramList) {
                        if (Utils.ParseEnum<ParamType>(_item.wParamType) == ParamType.CHECKBOX) {
                            InsertCheckBox _checkBox = InsertCheckBoxs.FirstOrDefault(p => p.wParamName == _item.wParamName);
                            if (_checkBox != null && _checkBox.wIsChecked) {
                                isSelectedAgentLevel = true;
                                break;
                            }
                        }

                        if (Utils.ParseEnum<ParamType>(_item.wParamType) == ParamType.MLISTBOX) {
                            InsertListBox _mList = InsertMutiListBoxs.FirstOrDefault(p => p.wParamName == _item.wParamName);
                            if (_mList != null && _mList.wListBoxOption.Any(s => s.IsSelected)) {
                                isSelectedAgentLevel = true;
                                break;
                            }
                        }
                    }
                    if (!isSelectedAgentLevel && String.IsNullOrWhiteSpace(UcAgentCdVM.wAgentCode)) {
                        ShowMessage(DialogType.Caution, Lang.msgRptBusinessRollingInputWarning);
                        return "";
                    }
                }



                _strExtend = string.Format("pReport={0}&pShift={1}&pCompMainNo={2}&pLineGrp={3}&pLoginLocation={4}&pLoginLocName={5}&pLangCode={6}&pUpdateUserRid={7}",
                    __crtFunCd, LoginInfo.wInputShift, LoginInfo.wCompMainNo, LoginInfo.wLineGrp, LoginInfo.wLocation, LoginInfo.wLocationName, LoginInfo.wPrintoutLang, UpdateUserRid ?? 0);
                string _value = String.Empty;
                foreach (var _item in __paramList) {
                    ParamType _tmpType = Utils.ParseEnum<ParamType>(_item.wParamType);
                    switch (Utils.ParseEnum<ParamType>(_item.wParamType)) {
                        case ParamType.TEXTBOX:
                            InsertTextBox _texBox = InsertTextBoxs.FirstOrDefault(p => p.wParamName == _item.wParamName);
                            if (_texBox != null) {
                                //if (_item.wIsNull.ToString().Equals(ConstantString.CHECKBOXVALUE_N) && string.IsNullOrWhiteSpace(_texBox.wTextBox))
                                //    throw new CustomException(DialogType.Error, string.Format("{0}: {1}", Utils.GetLangByKey(_texBox.wTextBlock), Lang.msgNeedValue));

                                if (!string.IsNullOrWhiteSpace(_item.wInputValidation)) {
                                    Regex _rg = new Regex(_item.wInputValidation);
                                    if (!string.IsNullOrWhiteSpace(_texBox.wTextBox) && !_rg.IsMatch(_texBox.wTextBox))
                                        throw new CustomException(DialogType.Error, string.Format("{0}: {1}", Utils.GetLangByKey(_texBox.wTextBlock), Lang.msgRegNotMath));
                                }
                                _value = string.Format(_item.wParamName, _texBox.wTextBox);
                            }
                            break;
                        case ParamType.DATEPICKER:
                            InsertDatePicker _datePicker = InsertDatePickers.FirstOrDefault(p => p.wParamName == _item.wParamName);
                            if (_datePicker != null) _value = string.Format(_item.wParamName, _datePicker.wDate.ToString(ConstantString.STR_DATE));
                            break;
                        case ParamType.COMBOBOX:
                            InsertComboBox _comboBox = InsertComboBoxs.FirstOrDefault(p => p.wParamName == _item.wParamName);
                            if (_comboBox != null && _comboBox.wSelectOption != null) _value = string.Format(_item.wParamName, _comboBox.wSelectOption.Key);

                            // int _compNo = SysInfo.UcCompany.Where(x => x.wCageCodeIn == _comboBox.wSelectOption.Key).Select(s => s.wCompNo).FirstOrDefault();
                            break;
                        case ParamType.LISTBOX:
                            InsertListBox _listBox = InsertListBoxs.FirstOrDefault(p => p.wParamName == _item.wParamName);
                            if (_listBox != null && _listBox.wSelectOption != null) _value = string.Format(_item.wParamName, _listBox.wSelectOption.Key);
                            break;
                        case ParamType.MLISTBOX:
                            InsertListBox _mutiListBox = InsertMutiListBoxs.FirstOrDefault(p => p.wParamName == _item.wParamName);
                            string _selectedValue = "";
                            for (int i = 0; i < _mutiListBox.wListBoxOption.Count; i++) {
                                if (((Share.Models.Option)_mutiListBox.wListBoxOption[i]).IsSelected) {
                                    if (!string.IsNullOrEmpty(_selectedValue))
                                        _selectedValue += ",";
                                    _selectedValue += ((Share.Models.Option)_mutiListBox.wListBoxOption[i]).Key;
                                }
                            }
                            if (__crtFunCd == "ROLLINGOPENPLACERPT" && string.IsNullOrWhiteSpace(_selectedValue)) {
                                throw new CustomException(DialogType.Error, Lang.msgRptNeedShareGrp);
                            }
                            _value = string.Format(_item.wParamName, _selectedValue);
                            break;
                        case ParamType.MCHECKLIST:
                            InsertListBox _mutiCheckList = InsertMutiListBoxs.FirstOrDefault(p => p.wParamName == _item.wParamName);
                            string[] _listResult = new string[_mutiCheckList.wListBoxOption.Count];
                            for (int i = 0; i < _mutiCheckList.wListBoxOption.Count; i++) {
                                if (((Share.Models.Option)_mutiCheckList.wListBoxOption[i]).IsSelected)
                                    _listResult[i] = "Y";
                                else
                                    _listResult[i] = "N";
                            }
                            _value = string.Format(_item.wParamName, _listResult);
                            break;
                        case ParamType.CHECKBOX:
                            InsertCheckBox _checkBox = InsertCheckBoxs.FirstOrDefault(p => p.wParamName == _item.wParamName);
                            if (_checkBox != null) _value = string.Format(_item.wParamName, _checkBox.wIsChecked ? ConstantString.CHECKBOXVALUE_Y : ConstantString.CHECKBOXVALUE_N);
                            break;
                        case ParamType.UC_CAGE:
                            InsertComboBox _cageComboBox = InsertComboBoxs.FirstOrDefault(p => p.wParamName == _item.wParamName);
                            if (_cageComboBox != null && _cageComboBox.wSelectOption != null) _value = string.Format(_item.wParamName, _cageComboBox.wSelectOption.Key);

                            int _compNo = SysInfo.UcCompany.Where(x => x.wCageCodeIn == _cageComboBox.wSelectOption.Key).Select(s => s.wCompNo).FirstOrDefault();
                            _value += @"&" + string.Format("pCompNo={0}", _compNo);
                            break;
                        case ParamType.UC_COMP_L:
                        case ParamType.UC_COMP_D:
                        case ParamType.UC_DISTIC:
                            if (UcCompanyVM != null) {
                                string _location = String.Empty;
                                string _locationName = String.Empty;
                                string _locationGrp = String.Empty;
                                string _company = String.Empty;
                                string _cage = string.Empty;
                                string _currcode = string.Empty;
                                string _chipCode = string.Empty;
                                string _chiptype = string.Empty;
                                string _playtype = string.Empty;
                                string _custType = string.Empty;
                                string _cageCodeIn = string.Empty;

                                if (UcCompanyVM.SelectedLocation != null) {
                                    _location = UcCompanyVM.SelectedLocation.wLocation;
                                    _locationName = UcCompanyVM.SelectedLocation.wTitle;
                                    _locationGrp = UcCompanyVM.SelectedLocation.wLocationGrp;
                                    //_currcode = UcCompanyVM.SelectedLocation.wCurrCode;
                                    _currcode = UcCompanyVM.wCurrCode;
                                    _chipCode = UcCompanyVM.wChipCode;
                                    _chiptype = UcCompanyVM.wChipType;
                                    _playtype = UcCompanyVM.wPlayType;
                                    _custType = UcCompanyVM.wDoubleIdentity;
                                    _cageCodeIn = UcCompanyVM.wCageCodeIn;

                                }
                                if (_tmpType.Equals(ParamType.UC_COMP_L) && UcCompanyVM.MutilComp != null && UcCompanyVM.MutilComp.SelectedItems != null) {
                                    _company = string.Join(",", UcCompanyVM.MutilComp.SelectedItems.ToList().Select(q => q.wCompNo).ToArray<int>());
                                    _cage = string.Join(",", UcCompanyVM.MutilComp.SelectedItems.ToList().Select(q => q.wCageCodeIn).ToArray<string>());
                                }

                                if (_tmpType.Equals(ParamType.UC_COMP_D)) {
                                    _company = UcCompanyVM.wCompNo.ToString();
                                    _cage = UcCompanyVM.wCageCodeIn;
                                }

                                _value = string.Format(_item.wParamName, _location, _locationName, _locationGrp, _company, _currcode, _chipCode, _chiptype, _playtype, _custType, _cageCodeIn, _cage);
                            }
                            break;


                        case ParamType.UC_AGENT:
                            if (UcAgentCdVM != null) {
                                if (__crtFunCd == "VIPCONTACTTRANRPT") {

                                } else if (__crtFunCd != "RSPECIALMARKERRPT") {//報表-->營運借貸報表單獨處理
                                    if (_item.wIsNull.ToString().Equals(ConstantString.CHECKBOXVALUE_N) && String.IsNullOrWhiteSpace(UcAgentCdVM.wAgentCode))
                                        throw new CustomException(DialogType.Error, Lang.msgRptNeedAgentCd);
                                }
                                _value = string.Format(_item.wParamName, UcAgentCdVM.wAgentCodeIn, UcAgentCdVM.wAgentCode, UcAgentCdVM.wAgentCName, UcAgentCdVM.AgentData != null ? UcAgentCdVM.AgentData.wAgentCode : null);
                                if (!string.IsNullOrEmpty(UcAgentCdVM.wAgentCodeIn)) {
                                    __PageAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
                                }
                            }
                            break;
                        case ParamType.UC_AGENT_R:
                            if (UcAgentCdVM != null) {
                                if (__crtFunCd != "RSPECIALMARKERRPT") {//報表-->營運借貸報表單獨處理
                                    if (_item.wIsNull.ToString().Equals(ConstantString.CHECKBOXVALUE_N) && String.IsNullOrWhiteSpace(UcAgentCdVM.wAgentCode))
                                        throw new CustomException(DialogType.Error, Lang.msgRptNeedAgentCd);
                                }
                                _value = string.Format(_item.wParamName, UcAgentCdVM.wAgentCodeIn, UcAgentCdVM.wAgentCode, UcAgentCdVM.wAgentCName, UcAgentCdVM.AgentData != null ? UcAgentCdVM.AgentData.wAgentCode : null, UcAgentCdVM.wIsCompRelate ? "Y" : "N");
                                if (!string.IsNullOrEmpty(UcAgentCdVM.wAgentCodeIn)) {
                                    __PageAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
                                }
                            }
                            break;

                        case ParamType.UC_AGENT_I:
                            if (UcAgentCd_I_VM != null) {
                                if (_item.wIsNull.ToString().Equals(ConstantString.CHECKBOXVALUE_N) && String.IsNullOrWhiteSpace(UcAgentCd_I_VM.wAgentCode))
                                    throw new CustomException(DialogType.Error, Lang.msgRptNeedAgentCd_I);
                                _value = string.Format(_item.wParamName, UcAgentCd_I_VM.wAgentCodeIn, UcAgentCd_I_VM.wAgentCode, UcAgentCd_I_VM.wAgentCName);
                            }
                            break;
                        case ParamType.UC_LVLSET:
                            if (UcLevelSetVM != null && UcLevelSetVM.SelectedLevelSet != null)
                                _value = string.Format(_item.wParamName, UcLevelSetVM.SelectedLevelSet.wAgentLevel, UcLevelSetVM.wShowSubLevel, UcLevelSetVM.SelectedLevelSet.wCName);
                            break;
                        case ParamType.UC_DATE_DR:
                            InsertUcDateTimePeriodVM _InsertUcDateTime = InsertUcDateTimePeriodList.FirstOrDefault(p => p.wParamName == _item.wParamName);
                            if (_InsertUcDateTime != null) {
                                UcDateTimePeriodViewModel _UcDateTimePeriodVM = _InsertUcDateTime.UcDateTimePeriodVM;

                                if (_UcDateTimePeriodVM.wToDateTime != null) {
                                    DateTime _toTime = (DateTime)_UcDateTimePeriodVM.wToDateTime;
                                    if (__crtFunCd != "AGENTCREDITPRESET" && __crtFunCd != "ROPERATERPT") { //營運報表,代理臨時批額報表 日期不加1
                                        _toTime = _toTime.AddDays(1).AddSeconds(-1);
                                    }
                                    _value = string.Format(_item.wParamName, Utils.DateTimeToString(_UcDateTimePeriodVM.wFmDateTime), Utils.DateTimeToString(_toTime));
                                } else {
                                    _value = string.Format(_item.wParamName, Utils.DateTimeToString(_UcDateTimePeriodVM.wFmDateTime), Utils.DateTimeToString(_UcDateTimePeriodVM.wToDateTime));
                                }
                                /*
                                 *第二次取值時為NULL,Fix 2016-10-27
                                UcDateTimePeriodVM = _InsertUcDateTime.UcDateTimePeriodVM;

                                if (UcDateTimePeriodVM.wToDateTime != null) {
                                    DateTime _toTime = (DateTime)UcDateTimePeriodVM.wToDateTime;
                                    _toTime = _toTime.AddDays(1).AddSeconds(-1);
                                    _value = string.Format(_item.wParamName, Utils.DateTimeToString(UcDateTimePeriodVM.wFmDateTime), Utils.DateTimeToString(_toTime));
                                } else
                                    _value = string.Format(_item.wParamName, Utils.DateTimeToString(UcDateTimePeriodVM.wFmDateTime), Utils.DateTimeToString(UcDateTimePeriodVM.wToDateTime));
                                    */
                            }
                            break;
                        case ParamType.UC_INT_RA:
                            InsertUcIntRangeVM _InsertUcIntRange = InsertUcIntRangeList.FirstOrDefault(p => p.wParamName == _item.wParamName);
                            if (_InsertUcIntRange != null) {
                                UcIntRangeVM = _InsertUcIntRange.UcIntRangeVM;
                                _value = string.Format(_item.wParamName, UcIntRangeVM.wFmInt, UcIntRangeVM.wToInt);
                            }
                            break;
                        case ParamType.UC_DATE_P:
                        case ParamType.UC_DATE_PT:
                        case ParamType.UC_DATE_PD:
                            if (UcDateTimePeriodVM != null)
                                _value = string.Format(_item.wParamName, Utils.DateTimeToString(UcDateTimePeriodVM.wFmDateTime), Utils.DateTimeToString(UcDateTimePeriodVM.wToDateTime));
                            if (_tmpType.Equals(ParamType.UC_DATE_PT) || _tmpType.Equals(ParamType.UC_DATE_PD)) {
                                DateTime _toTime = UcDateTimePeriodVM.wToDateTime.GetValueOrDefault(DateTime.Now);
                                _toTime = _toTime.AddHours(_toTime.Hour * -1).AddMinutes(_toTime.Minute * -1).AddSeconds(_toTime.Second * -1);
                                _toTime = _toTime.AddHours(23).AddMinutes(59).AddSeconds(59);

                                _value = string.Format(_item.wParamName, Utils.DateTimeToString(UcDateTimePeriodVM.wFmDateTime, ConstantString.STR_DATE), Utils.DateTimeToString(_toTime));
                            }
                            break;
                        case ParamType.UC_DATE_IS:
                            if (UcDateIssueTimePeriodVM != null)
                                _value = string.Format(_item.wParamName, Utils.DateTimeToString(UcDateIssueTimePeriodVM.wFmDateTime), Utils.DateTimeToString(UcDateIssueTimePeriodVM.wToDateTime));
                            break;
                        case ParamType.UC_DATE:
                            InsertDate _date = InsertDates.FirstOrDefault(p => p.wParamName == _item.wParamName);
                            if (_date != null && _date.UcDateVM != null) _value = string.Format(_item.wParamName, _date.UcDateVM.wYearMth);
                            break;
                        case ParamType.UC_DATE_R:
                        case ParamType.UC_DATE_RA:
                            string _shiftDateRbt = String.Empty;
                            string _shiftRbt = String.Empty;
                            string _fDateRbt = String.Empty;
                            string _tDateRbt = String.Empty;
                            string _yearMthRbt = String.Empty;
                            if (IsCheckDATE_S && UcRbtDateShiftVM != null) {
                                _shiftDateRbt = Utils.DateTimeToString(UcRbtDateShiftVM.wDate ?? DateTime.UtcNow.Date);
                                _shiftRbt = UcRbtDateShiftVM.wShift;
                            }
                            if (IsCheckDATE_P && UcDateTimePeriodVM != null) {
                                _fDateRbt = Utils.DateTimeToString(UcDateTimePeriodVM.wFmDateTime);
                                _tDateRbt = Utils.DateTimeToString(UcDateTimePeriodVM.wToDateTime);
                            }
                            if (IsCheckDATE && UcRbtDateVM != null) {
                                _yearMthRbt = UcRbtDateVM.wYearMth;
                            }
                            _value = string.Format(_item.wParamName, _shiftDateRbt, _shiftRbt, _fDateRbt, _tDateRbt, _yearMthRbt);
                            break;
                        case ParamType.UC_DATE_SD:
                            string _shiftDate = String.Empty;
                            string _shift = String.Empty;
                            if (UcRbtDateShiftVM != null) {
                                _shiftDate = Utils.DateTimeToString(UcRbtDateShiftVM.wDate ?? DateTime.UtcNow.Date);
                                _shift = UcRbtDateShiftVM.wShift;
                            }
                            _value = string.Format(_item.wParamName, _shiftDate, _shift);
                            break;

                        case ParamType.UC_DATE_YM:
                            if (IsCheckDATE_P && UcDateTimePeriodVM != null) {
                                _fDateRbt = Utils.DateTimeToString(UcDateTimePeriodVM.wFmDateTime);
                                _tDateRbt = Utils.DateTimeToString(UcDateTimePeriodVM.wToDateTime);
                            } else {
                                _fDateRbt = _tDateRbt = String.Empty;
                            }
                            if (IsCheckDATE && UcRbtDateVM != null) {
                                _yearMthRbt = UcRbtDateVM.wYearMth;
                            } else {
                                _yearMthRbt = String.Empty;
                            }
                            _value = string.Format(_item.wParamName, _yearMthRbt, _fDateRbt, _tDateRbt);
                            break;
                        case ParamType.UC_DEPS_D:
                        case ParamType.UC_DEPS_V:
                            if (UcDepSearchVM != null) {
                                _value = string.Format(_item.wParamName, UcDepSearchVM.wSearchType, UcDepSearchVM.wDayIssueInterest, UcDepSearchVM.wVoucherNo, UcDepSearchVM.PJHold, UcDepSearchVM.StoreHoldM);
                            }
                            break;
                        case ParamType.UC_CUST:
                            if (UcCustVM != null) {
                                if (_item.wIsNull.ToString().Equals(ConstantString.CHECKBOXVALUE_N) && String.IsNullOrWhiteSpace(UcCustVM.wCustomerCode))
                                    throw new CustomException(DialogType.Error, Lang.msgRptNeedCustomerName);
                                _value = string.Format(_item.wParamName, UcCustVM.wCustomerID);
                            }
                            break;
                        case ParamType.UC_LABEL:
                        case ParamType.UC_LABEL_C:
                            if (UcAgentSummaryLabelVM != null) {
                                _value = string.Format(_item.wParamName, string.Join(",", UcAgentSummaryLabelVM.Labels.SelectedItems.ToList().Select(q => q.Key).ToArray<string>()));
                            }
                            break;
                        case ParamType.UC_FXRATE:
                            if (UcMthEndFxRateVM != null) {
                                _value = string.Format(_item.wParamName, UcMthEndFxRateVM.wYear + UcMthEndFxRateVM.wMonth, UcMthEndFxRateVM.wCurrCode);
                            }
                            break;
                        case ParamType.UC_DEPT:
                            if (UcDepartmentVM != null) {
                                if (__crtFunCd == "AGENTMDCONTACTNOTERPT") {
                                    _value = string.Format(_item.wParamName, UcDepartmentVM.wDepartmentRid, UcDepartmentVM.wTeamRid);
                                } else
                                    _value = string.Format(_item.wParamName, UcDepartmentVM.wTeamRid);

                            }
                            break;
                        case ParamType.UC_QUE:
                            if (UcQuestionnaireVM != null) {
                                string _q1Ans = String.Empty;
                                string _q2Ans = String.Empty;
                                string _q3Ans = String.Empty;
                                string _q4Ans = String.Empty;
                                string _q5Ans = String.Empty;
                                string _version = String.Empty;
                                _q1Ans = string.Join(",", UcQuestionnaireVM.QueQ1AnsList.SelectedItems.ToList().Select(q => q.Key).ToArray<string>());
                                _q2Ans = string.Join(",", UcQuestionnaireVM.QueQ2AnsList.SelectedItems.ToList().Select(q => q.Key).ToArray<string>());
                                _q3Ans = string.Join(",", UcQuestionnaireVM.QueQ3AnsList.SelectedItems.ToList().Select(q => q.Key).ToArray<string>());
                                _q4Ans = string.Join(",", UcQuestionnaireVM.QueQ4AnsList.SelectedItems.ToList().Select(q => q.Key).ToArray<string>());
                                _q5Ans = string.Join(",", UcQuestionnaireVM.QueQ5AnsList.SelectedItems.ToList().Select(q => q.Key).ToArray<string>());

                                _value = string.Format(_item.wParamName, UcQuestionnaireVM.SelectedVersion.Key, _q1Ans, _q2Ans, _q3Ans, _q4Ans, _q5Ans);
                            }
                            break;
                        case ParamType.UC_SEARCH:
                            if (SearchPanelVM != null) {
                                long? _usrID = 0;

                                _value = string.Format(_item.wParamName,
                                            _usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID,
                                            (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "",
                                            (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "MEMBER",
                                            (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0
                                        );
                            }
                            break;
                        default:
                            break;
                    }
                    //2019-08-15 12:11:55 UE系統去掉pPenaltyType, pPenaltyType改爲IOU,否則報表出來會顯示營運的類型
                    if (SysInfo.IsTelB && string.IsNullOrEmpty(_value)) {
                        if (_item.wParamName == "pPenaltyType={0}") {
                            _value = string.Format(_item.wParamName, "IOU");
                        } else if (_item.wParamName == "pMType={0}") {
                            _value = string.Format(_item.wParamName, "IOU");
                        }
                    }

                    if (!string.IsNullOrWhiteSpace(_value)) {
                        _strExtend += @"&" + _value;
                        //2019-08-02 19:45 Fix 頁面有些控件沒顯示出來, 取參數時有Bug
                        _value = string.Empty;
                    }
                }
                //報表-->營運借貸表 這個比較特殊，選擇下線的時候必須填戶口，這個單獨處理
                if (__crtFunCd == "RSPECIALMARKERRPT" && _strExtend.Contains("pShowSubLevel=Y") && UcAgentCdVM != null && String.IsNullOrWhiteSpace(UcAgentCdVM.wAgentCode)) {
                    throw new CustomException(DialogType.Error, Lang.msgRptNeedAgentCd);
                }

                if (__crtFunCd == "RREMITTANCERPT") {
                    _strExtend += @"&" + string.Format("pCompNo={0}", LoginInfo.wCompNo);
                }

                if (__crtFunCd == "CREDITISDIRECTACCEXPIRERPT") {
                    _strExtend += @"&" + string.Format("pYearMth={0}", LoginInfo.wYearMth);
                }

                if (__crtFunCd == "RFOREIGNCUSTWLRPT" || __crtFunCd == "RFOREIGNCOMPWLRPT") {
                    _strExtend += @"&" + string.Format("pForeignV2={0}", SysInfo.GetLoginInfoSysParam("IS_ENABLE_FOREIGNV2", ""));
                }

                _strExtend += @"&" + string.Format("pUsrRid={0}", base.UpdateUserRid.ToString());

            } catch (Exception ex) {
                ShowMessage(DialogType.Caution, ex.Message.ToString());
                return "";
                //throw;
            }
            return _strExtend;
        }

        #region "導出報表"
        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            if (!string.IsNullOrEmpty(pParam)) {
                if (UcMthEndFxRateVM != null)
                    UcMthEndFxRateVM.SaveMthEndFxRate();
                ReportRepository _repository = new ReportRepository();
                GetExcelExportRp _grp = new GetExcelExportRp();
                string _taskKey = Variable.Get_IncrementTaskKey("Report");
                bool _isNoData = false;
                try {
                    GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                    if (_rp == null) return;
                    if (_rp.msg == ConstantString.STR_OK) {
                        this.IsBusy = true;
                        SetTaskInProgress(true, "Excel", _taskKey, Utils.GetLangByKey("type" + pFunctionCd + "_Report"), true, null, "", "", null);

                        _grp = await _repository.GetExcelExport(_rp.bToken, pFunctionCd);

                        if (_grp.msg == "OK") {
                            if (_grp.pData == null || _grp.pData.Length == 0) {
                                _isNoData = true;
                                throw new CustomException(Lang.global_msgNoRecord);
                            }
                            Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                        } else {
                            _isNoData = true;
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                        }
                    } else {
                        //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                    }
                } catch (CustomException _ce) {
                    _isNoData = true;
                    ShowMessage(_ce.dialogType, _ce.Message);
                } catch (Exception ex) {
                    _isNoData = true;
                    throw ex;
                } finally {
                    this.IsBusy = false;
                    bool _isShowMsg = (_isNoData) ? false : true;
                    bool _isRemoveProgress = (_isNoData) ? true : false;
                    SetTaskInProgress(false, "Excel", _taskKey, Utils.GetLangByKey("type" + pFunctionCd + "_Report"), true, new ModelBase() { bData = _grp.pData, bFunctionCd = pFunctionCd, bActionType = ActionType.EXPORT }, "RollsMary.Report.dll", "RollsMary.Report.View.ReportOperationView", null, _isRemoveProgress, _isShowMsg);

                }
            }
        }

        private async void Call_ActiveReport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            if (!string.IsNullOrEmpty(pParam)) {
                ReportRepository _repository = new ReportRepository();
                GetActiveRptRp _grp = new GetActiveRptRp();
                string _taskKey = Variable.Get_IncrementTaskKey("Report");
                bool _isNoData = false;
                try {
                    GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                    if (_rp == null) return;
                    if (_rp.msg == ConstantString.STR_OK) {
                        this.IsBusy = true;
                        SetTaskInProgress(true, "Pdf", _taskKey, Utils.GetLangByKey("type" + pFunctionCd + "_Report"), true, null, "", "", null);
                        _grp = await _repository.GetActiveReport(_rp.bToken);
                        if (_grp.msg == "OK") {
                            if (_grp.pData == null || _grp.pData.Length == 0) {
                                _isNoData = true;
                                throw new CustomException(Lang.global_msgNoRecord);
                            }
                            Open_Files(_grp.pData, pFunctionCd, ExportFileType.PDF, 0);
                        } else {
                            _isNoData = true;
                            if (pFunctionCd.Equals("RMDWINLOSSRPTV5")) {
                                if (!string.IsNullOrEmpty(_grp.msgInfo)) {
                                    ShowMessage(DialogType.Error, _grp.msgInfo);
                                } else {
                                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                                }
                            } else {
                                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                            }
                        }
                    } else {
                        //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                    }
                } catch (CustomException _ce) {
                    ShowMessage(_ce.dialogType, _ce.Message);
                } catch (Exception ex) {
                    throw ex;
                } finally {
                    this.IsBusy = false;
                    bool _isShowMsg = (_isNoData) ? false : true;
                    bool _isRemoveProgress = (_isNoData) ? true : false;
                    SetTaskInProgress(false, "Pdf", _taskKey, Utils.GetLangByKey("type" + pFunctionCd + "_Report"), true, new ModelBase() { bData = _grp.pData, bFunctionCd = pFunctionCd, bActionType = ActionType.PRINT }, "RollsMary.Report.dll", "RollsMary.Report.View.ReportOperationView", null, _isRemoveProgress, _isShowMsg);


                }
            }
        }

        #endregion "導出報表"

        private void ResetData() {
            InsertTextBoxs.Clear();
            InsertDatePickers.Clear();
            InsertComboBoxs.Clear();
            InsertListBoxs.Clear();
            InsertMutiListBoxs.Clear();
            InsertMutiCheckList.Clear();
            InsertCheckBoxs.Clear();
            InsertDates.Clear();
            InsertUcDateTimePeriodList.Clear();
        }

        private void SetDICJ(string pFunctionCd, List<GetParamListResult> pLst) {
            if (LoginInfo.wIsDICJ) {
                switch (pFunctionCd) {
                    case "ROLLING1RPT":
                        if (pLst != null) {
                            pLst.RemoveAll(q => q.wParamName == "pShowTour={0}" ||
                                        q.wParamName == "pRtnCur={0}" ||
                                        q.wParamName == "pIsCompAcc={0}" ||
                                        q.wParamName == "pIsSCMTelB={0}" ||
                                        q.wParamName == "pIsSpecialCashAcc={0}" ||
                                        q.wParamName == "pIsSpecialMAcc={0}" ||
                                        q.wParamName == "pIsSpecAppMAcc={0}" ||
                                        q.wParamName == "pIsEasyBet={0}");
                            pLst.Where(q => q.wParamName == "pGroupByMType={0}").Select(q => { q.wLabelName = q.wLabelName + "_DICJ"; return q; }).ToList();
                        }
                        break;
                    case "ROLLING2RPT":
                    case "ROLLING2RPT_DICJ":
                        if (pLst != null) {
                            pLst.RemoveAll(q => q.wParamName == "pShowTour={0}");
                        }
                        break;
                }
            }
        }

        /// <summary>
        /// 處理UE時不顯示某些條件
        /// </summary>
        /// <param name="pFunctionCd"></param>
        /// <param name="pLst"></param>
        private void SetTelB(string pFunctionCd, List<GetParamListResult> pLst) {
            if (SysInfo.IsTelB) {
                switch (pFunctionCd) {
                    case "ROLLING1RPT":
                    case "ROLLING2RPT":
                    case "ROLLING2RPT_DICJ":
                        if (pLst != null) {
                            pLst.RemoveAll(q => q.wLabelName == "txtShowInterCompanyInfo");
                        }
                        break;
                }
            }
        }
        #endregion private functions

        #region "publi override function"

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.REPORTSUMMARY;
            TitleName = Lang.txtReport;
            ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                string pFunctionCd = ParamIn.bFunctionCd;
                LoadParamData(pFunctionCd);
            }
            base.Preload();
        }

        public override bool Before_PrintCommand() {
            if (SelectedItemResult == null) {
                return false;
            }

            SearchStr = GetUrlParamters();
            if (string.IsNullOrEmpty(SearchStr)) {
                return false;
            }
            return base.Before_PrintCommand();
        }

        public override bool Before_ExportCommand() {
            if (SelectedItemResult == null) {
                return false;
            }

            SearchStr = GetUrlParamters();
            if (string.IsNullOrEmpty(SearchStr)) {
                return false;
            }
            return base.Before_ExportCommand();
        }

        public override void Run_PrintCommand() {

            //Special right For Load report with Agent is null 
            if (ReportItems.Where(q => q.wFunctionCd == __crtFunCd).Select(s => s.wCheckAgent).FirstOrDefault() == "Y" && UcAgentCdVM != null && String.IsNullOrWhiteSpace(UcAgentCdVM.wAgentCode)) {
                Check_ActionCodeProcess("RPT_CHECK_AGENT", new ModelBase() { bFunctionCd = "PRINT" }, __crtFunCd, Authorized);
            } else {
                try {
                    Call_ActiveReport(GetUrlParamters(), __crtFunCd);
                } catch (CustomException _ce) {
                    ShowMessage(_ce.dialogType, _ce.Message);
                } catch (Exception) {
                    throw;
                }
            }
            base.Run_PrintCommand();
        }
        private void CheckParam() {
            string paramCheck = GetUrlParamters();

        }

        public override void Run_ExportCommand() {
            CheckParam();
            //Special right For Load report with Agent is null 
            if (ReportItems.Where(q => q.wFunctionCd == __crtFunCd).Select(s => s.wCheckAgent).FirstOrDefault() == "Y" && UcAgentCdVM != null && String.IsNullOrWhiteSpace(UcAgentCdVM.wAgentCode)) {
                Check_ActionCodeProcess("RPT_CHECK_AGENT", new ModelBase() { bFunctionCd = "EXPORT" }, __crtFunCd, Authorized);
            } else {
                try {
                    Call_ExcelExport(GetUrlParamters(), __crtFunCd);
                } catch (CustomException _ce) {
                    ShowMessage(_ce.dialogType, _ce.Message);
                } catch (Exception) {
                    throw;
                }
            }

            base.Run_ExportCommand();
        }

        public override void Run_ResetCommand() {
            try {
                ResetData();
                LoadParamData(__crtFunCd);
            } catch (Exception) {
                throw;
            }
            base.Run_ResetCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == __crtFunCd && pActionType == "RPT_CHECK_AGENT" && pParam.bFunctionCd == "PRINT") {
                try {
                    Call_ActiveReport(GetUrlParamters(), __crtFunCd);
                } catch (CustomException _ce) {
                    ShowMessage(_ce.dialogType, _ce.Message);
                } catch (Exception) {
                    throw;
                }
            }
            if (pFunctionCd == __crtFunCd && pActionType == "RPT_CHECK_AGENT" && pParam.bFunctionCd == "EXPORT") {
                try {
                    Call_ExcelExport(GetUrlParamters(), __crtFunCd);
                } catch (CustomException _ce) {
                    ShowMessage(_ce.dialogType, _ce.Message);
                } catch (Exception) {
                    throw;
                }
            }

            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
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
        #endregion "public override function"
    }
}
