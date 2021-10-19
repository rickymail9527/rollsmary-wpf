using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using DevExpress.Xpf.Grid;
using GalaSoft.MvvmLight.CommandWpf;
using GalaSoft.MvvmLight.Messaging;
using Microsoft.Win32;
using Newtonsoft.Json;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.View;
using RollsMary.Agent.ViewModel.UserControls;
using RollsMary.Base.Model;
using RollsMary.Base.View.Popup;
using RollsMary.Base.ViewModel.Popup;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Helper.GoogleTranslate;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

//using RollsMary.Base.View.Popup;

namespace RollsMary.Agent.ViewModel {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class AgentSummaryViewModel : RollsMary.Base.ViewModel.ViewModelBase {


        const string GetAgentCredit_AgentSummary_type_Credit = "CREDIT";
        const string GetAgentCredit_AgentSummary_type_CREDITCAPITAL = "CREDITCAPITAL";
        const string GetAgentCredit_AgentSummary_type_POKER = "POKER";
        const string GetAgentCredit_AgentSummary_type_POKERPROS = "POKERPROS";

        const string GetAgentCredit_AgentSummary_type_CashLoan = "CASHLOAN";

        const string GetAgentCredit_AgentSummary_type_CREDITAMTFOREIGN = "CREDITAMTFOREIGN";
        const string GetAgentCredit_AgentSummary_type_CREDITAMTYELLOW = "CREDITAMTYELLOW";

        //OP#41838,APP登入解鎖及IVR解鎖
        const string UNLOCK_ACCOUNT = "UNLOCK_ACCOUNT";
        const string UNLOCK_IVR = "UNLOCK_IVR";

        public override void Cleanup() {


            if (__UcTopDateVM != null) {
                __UcTopDateVM.PropertyChanged -= __UcTopDateVM_PropertyChanged;
                __UcTopDateVM = null;
            }
            if (__UcAgentLabelVM != null) {
                __UcAgentLabelVM.PropertyChanged -= __UcAgentLabelVM_PropertyChanged;
                __UcAgentLabelVM.Cleanup();
                __UcAgentLabelVM = null;
            }

            if (__UcAgentLabel_MDRecoverVM != null) {
                __UcAgentLabel_MDRecoverVM.Cleanup();
                __UcAgentLabel_MDRecoverVM = null;
            }

            if (__ucAgentIDVM != null) {
                __ucAgentIDVM.Cleanup();
                __ucAgentIDVM = null;
            }
            if (__ucAgentPassportVM != null) {
                __ucAgentPassportVM.Cleanup();
                __ucAgentPassportVM = null;
            }
            if (__ucAgentPhotoVM != null) {
                __ucAgentPhotoVM.Cleanup();
                __ucAgentPhotoVM = null;
            }
            if (__ucAgentSignatureVM != null) {
                __ucAgentSignatureVM.Cleanup();
                __ucAgentSignatureVM = null;
            }
            if (__ucCustPhotoVM != null) {
                __ucCustPhotoVM.Cleanup();
                __ucCustPhotoVM = null;
            }
            if (__ucPhotoVM != null) {
                __ucPhotoVM.Cleanup();
                __ucPhotoVM = null;
            }
            if (__ucPhotoVM_MDBoss != null) {
                __ucPhotoVM_MDBoss.Cleanup();
                __ucPhotoVM_MDBoss = null;
            }
            if (__ucAgentApplicationVM != null) {
                __ucAgentApplicationVM.Cleanup();
                __ucAgentApplicationVM = null;
            }
            if (__UcAgentCreditLabelVM != null) {
                __UcAgentCreditLabelVM.Cleanup();
                __UcAgentCreditLabelVM = null;
            }

            if (_UcDataSummaryByPeriodVM_Rolling != null) {
                _UcDataSummaryByPeriodVM_Rolling.Cleanup();
            }


            Messenger.Default.Unregister<MessengerAction>(this, OnReladData);
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentSummaryViewModel>(TypeKey);
        }

        #region private properties

        private AuthorizedModel __Authorized = null;

        private Service.IAgentRepository __repository;

        private Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();

        private GetAgentSummaryRt __getAgentSummaryRt = new GetAgentSummaryRt();
        private GetAgentByAgentCodeRt __getAgentByAgentCodeRt = new GetAgentByAgentCodeRt();

        private GetAgentSummaryResult __agentSummaryData = new GetAgentSummaryResult();

        private GetAgentExpCreditResult __agentgentExpCreditData = new GetAgentExpCreditResult();
        private GetCustomer_UserControlResult __selectedCustItemData = null;
        private int __curAgentPhotoIndex = 0;
        private List<string> __detailTitleLst = new List<string>();

        //private ObservableCollection<GetAgentSummary_AmountByCageResult> __getAgentSummary_AmountByCageDataList = new ObservableCollection<GetAgentSummary_AmountByCageResult>();
        private ObservableCollection<GetAgentSummary_AgentAuthResult> __agentAuthByCodeInDataList = new ObservableCollection<GetAgentSummary_AgentAuthResult>();

        private ObservableCollection<GetAgentRemarkHisForAgentSummayResult> __agentRemarkHisForAgentSummayDataList = new ObservableCollection<GetAgentRemarkHisForAgentSummayResult>();
        private ObservableCollection<GetCustWinLossTranListResult> __custWinLossTranDataList = new ObservableCollection<GetCustWinLossTranListResult>();
        private ObservableCollection<GetPokerCustWinLossTranListResult> __PokerCustWinLossTranDataList = new ObservableCollection<GetPokerCustWinLossTranListResult>();
        private ObservableCollection<GetAgentCardInfoResult> __agentCardInfoDataList = new ObservableCollection<GetAgentCardInfoResult>();
        private ObservableCollection<GetSunPosExpTranListResult> __sunPosExpTranList = new ObservableCollection<GetSunPosExpTranListResult>();
        private ObservableCollection<GetRemittanceTranListResult> __remittanceTranList = new ObservableCollection<GetRemittanceTranListResult>();
        private ObservableCollection<GetRemittanceLabelResult> __remittanceLabelList = new ObservableCollection<GetRemittanceLabelResult>();
        private ObservableCollection<GetAgentSummary_AllIOUTraceResult> __agentSummary_ALLIOUTraceDataList = new ObservableCollection<GetAgentSummary_AllIOUTraceResult>();
        private ObservableCollection<GetCustomerChipTranInfoResult> __customerChipTranInfo = new ObservableCollection<GetCustomerChipTranInfoResult>();
        private ObservableCollection<GetAgentSummaryCredit_UpLvlResult> __agentSummaryCredit_Summary = new ObservableCollection<GetAgentSummaryCredit_UpLvlResult>();
        private ObservableCollection<GetAgentSummaryCredit_UpLvlResult> __agentSummaryCredit_Summary_UpLv = new ObservableCollection<GetAgentSummaryCredit_UpLvlResult>();
        private ObservableCollection<AgentSummaryCreditInfoModel> __agentSummaryCreditInfoDataList = new ObservableCollection<AgentSummaryCreditInfoModel>();
        private List<GetAgentSummaryCredit_UpLvl_DtlResult> __agentSummaryCredit_UpLvl_Dtl_Filter = new List<GetAgentSummaryCredit_UpLvl_DtlResult>();

        private ObservableCollection<Base.BaseService.GetAgentSummaryCredit_UpLvl_V3Result> __agentSummaryCredit_Summary_UpLv_V3 = new ObservableCollection<Base.BaseService.GetAgentSummaryCredit_UpLvl_V3Result>();
        private ObservableCollection<GetAgentSummary_RollingAmtResult> __agentSummary_RollingAmtDataList = new ObservableCollection<GetAgentSummary_RollingAmtResult>();
        private ObservableCollection<GetCustomer_UserControlResult> __customerDataList_All = new ObservableCollection<GetCustomer_UserControlResult>();
        private ObservableCollection<GetCustomer_UserControlResult> __customerDataList = new ObservableCollection<GetCustomer_UserControlResult>();
        private ObservableCollection<GetDocumentByRefRidResult> __agentDocList = new ObservableCollection<GetDocumentByRefRidResult>();
        private ObservableCollection<GetAgentContractLstResult> __agentRelatedDocList = new ObservableCollection<GetAgentContractLstResult>();
        private ObservableCollection<GetAgentTypeRatioResult> __agentTypeRatioList = new ObservableCollection<GetAgentTypeRatioResult>();
        private GetAgentTypeRatioRp __agentTypeRatioRp = new GetAgentTypeRatioRp();

        // AgentSummary_CompAll 集團概況
        private ObservableCollection<GetAgentSummary_AmountByCurrCodeResult> __agentSummaryCompAll_Summary;

        private ObservableCollection<GetAgentSummary_AmountByCurrCodeResult> __agentSummaryCompAll_Penalty;

        //Popup
        private ObservableCollection<GetAgentSummaryCredit_UpLvlResult> __PopCredit_Summary = new ObservableCollection<GetAgentSummaryCredit_UpLvlResult>();

        private ObservableCollection<GetAgentSummaryCredit_UpLvl_DtlResult> __PopCredit_Summary_Dtl = new ObservableCollection<GetAgentSummaryCredit_UpLvl_DtlResult>();
        private ObservableCollection<GetAgentSummaryCredit_UpLvl_AgentLevelResult> __PopCredit_Summary_AgLv = new ObservableCollection<GetAgentSummaryCredit_UpLvl_AgentLevelResult>();
        private ObservableCollection<GetAgentSummaryCredit_UpLvlResult> __PopCredit_Summary_UpLv = new ObservableCollection<GetAgentSummaryCredit_UpLvlResult>();
        private ObservableCollection<GetAgentSummaryCredit_UpLvl_DtlResult> __PopCredit_Summary_UpLv_Dtl = new ObservableCollection<GetAgentSummaryCredit_UpLvl_DtlResult>();
        private ObservableCollection<GetAgentSummaryCredit_UpLvl_AgentLevelResult> __PopCredit_Summary_UpLv_AgLv = new ObservableCollection<GetAgentSummaryCredit_UpLvl_AgentLevelResult>();
        private ObservableCollection<GetMonthlyInterestResult> __PopMonthlyInterest = new ObservableCollection<GetMonthlyInterestResult>();

        private ObservableCollection<GetAgentSummaryCredit_UpLvlResult> __CreditControlSummaryCredit_Summary = new ObservableCollection<GetAgentSummaryCredit_UpLvlResult>();

        public ObservableCollection<GetAgentSummaryCredit_UpLvlResult> CreditControlSummaryCredit_Summary {
            get { return __CreditControlSummaryCredit_Summary; }
            set { Set(() => CreditControlSummaryCredit_Summary, ref __CreditControlSummaryCredit_Summary, value); }
        }

        //Popup AgentSummary_CompAll 集團概況  For Popup
        private ObservableCollection<GetChipTranResult> __PopCompAll_Summary_ChipTran;

        private ObservableCollection<GetExpTranByAgentCageResult> __PopCompAll_Summary_ExpTran;
        private ObservableCollection<GetCapitalTran_StoreResult> __PopCompAll_Summary_CapitalTran;
        private ObservableCollection<GetAgentSummary_IOUStatusDtl2Result> __PopCompAll_Summary_IOUStatusDtl;

        //private ObservableCollection<GetRollChkSum_ByCurrCodeResult> __PopCompAll_Summary_RollChkSum;
        private ObservableCollection<GetIOUPenalty_Grp_AgentResult> __PopCompAll_Summary_IOUPenalty;

        //跟進組別詳細
        private List<GetAgentFollowGroupDetailResult> __MainResponseStaffLst = new List<GetAgentFollowGroupDetailResult>();

        private List<GetAgentFollowGroupDetailResult> __BdGroupLst = new List<GetAgentFollowGroupDetailResult>();
        private List<GetAgentFollowGroupDetailResult> __MarketResponseStaffLst = new List<GetAgentFollowGroupDetailResult>();
        private List<GetAgentFollowGroupDetailResult> __OverseaResponseStaffLst = new List<GetAgentFollowGroupDetailResult>();

        private List<GetAgentIdentityLstResult> AgentIdentityLstData = new List<GetAgentIdentityLstResult>();

        private List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result> data;

        private Visibility __IsNoPlan = Visibility.Collapsed;
        public Visibility IsNoPlan { get { return __IsNoPlan; } set { Set(() => IsNoPlan, ref __IsNoPlan, value); } }

        private Visibility __Is60Return = Visibility.Collapsed;
        public Visibility Is60Return { get { return __Is60Return; } set { Set(() => Is60Return, ref __Is60Return, value); } }

        private Visibility __IsCreditTypeStopM = Visibility.Collapsed;
        public Visibility IsCreditTypeStopM { get { return __IsCreditTypeStopM; } set { Set(() => IsCreditTypeStopM, ref __IsCreditTypeStopM, value); } }

        private Visibility __IsCreditOver = Visibility.Collapsed;
        public Visibility IsCreditOver { get { return __IsCreditOver; } set { Set(() => IsCreditOver, ref __IsCreditOver, value); } }

        private Visibility __IsMthIntreLate = Visibility.Collapsed;
        public Visibility IsMthIntreLate { get { return __IsMthIntreLate; } set { Set(() => IsMthIntreLate, ref __IsMthIntreLate, value); } }

        private Visibility __IsHoldComm = Visibility.Collapsed;
        public Visibility IsHoldComm { get { return __IsHoldComm; } set { Set(() => IsHoldComm, ref __IsHoldComm, value); } }

        private Visibility __IsSmallAmount = Visibility.Collapsed;
        public Visibility IsSmallAmount { get { return __IsSmallAmount; } set { Set(() => IsSmallAmount, ref __IsSmallAmount, value); } }

        private Visibility __IsCompliance = Visibility.Collapsed;
        public Visibility IsCompliance { get { return __IsCompliance; } set { Set(() => IsCompliance, ref __IsCompliance, value); } }

        private Visibility __IsCreditExpire = Visibility.Collapsed;
        public Visibility IsCreditExpire { get { return __IsCreditExpire; } set { Set(() => IsCreditExpire, ref __IsCreditExpire, value); } }

        public Visibility IsShowSCC_Bal_after {
            get {
                if (UcCompAllStatusVM.wLocation == "" && UcCompAllStatusVM.wCompNo == 0 //&& LoginInfo.wDept == "IT"
                    ) {
                    return Visibility.Visible;
                } else {
                    return Visibility.Collapsed;
                }
            }
        }

        private bool __IsMarkerHoldComm = false;
        public bool IsMarkerHoldComm { get { return __IsMarkerHoldComm; } set { Set(() => IsMarkerHoldComm, ref __IsMarkerHoldComm, value); } }

        #endregion private properties

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENT_SUMMARY;
            base.TitleName = Lang.global_txtAgentSummary;

            base.Set_ViewModel();
        }

        //Constructor
        /// <summary>
        /// Initializes a new instance of the AgentSummaryViewModel class.
        /// </summary>
        public AgentSummaryViewModel(Service.IAgentRepository pRepository) {
            __repository = pRepository;

            EditAccountTypeCommand = new RelayCommand(OnEditAccountTypeCommand);
            Call_FinancialCentreCommand = new RelayCommand(Call_FinancialCentre);
            Call_FinancialCentre_InactiveCommand = new RelayCommand(Call_FinancialCentre_Inactive);
            ShowAdvButtonCommand = new RelayCommand(() => ShowAgentSummaryAuthButton_ADV = !ShowAgentSummaryAuthButton_ADV);
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));
            PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));
            PopPage_BPlayCommand = new RelayCommand<object>((param) => Pop_Page_BPlay(param));
            PopPage_APlayCommand = new RelayCommand<object>((param) => Pop_Page_APlay(param));
            AuthCommand = new RelayCommand(OnAuthCommand);
            ShowIVRStatusCommand = new RelayCommand(OnShowIVRStatusCommand);
            AddNewAgentRemarkHisCommand = new RelayCommand(OnAddNewAgentRemarkHisCommand);
            EditAgentCommand = new RelayCommand(OnEditAgentCommand);
            EditAgentExtCommand = new RelayCommand(OnEditAgentExtCommand);
            EditAgentExtMembershipCommand = new RelayCommand(OnEditAgentExtMembershipCommand);
            EditAgentIDCommand = new RelayCommand(OnEditAgentIDCommand);
            NewUnderAgentCommand = new RelayCommand(OnNewUnderAgentCommand);
            NewAuthorizeCommand = new RelayCommand(OnNewAuthorizeCommand);
            AddNewIOUCommand = new RelayCommand(OnAddNewIOUCommand);
            SettleTranCommand = new RelayCommand(OnSettleTranCommand);
            SettleTran_V3Command = new RelayCommand(OnSettleTran_V3Command);
            CreateLIMOBookingCommand = new RelayCommand(OnCreateLIMOBookingCommand);
            AddNewExpCommand = new RelayCommand(OnAddNewExpCommand);
            EditCreditCommand = new RelayCommand(OnEditCreditCommand);
            LatestSalaryCommand = new RelayCommand(OnLatestSalaryCommand);
            New2ndShareHolderGroupCommand = new RelayCommand(OnNew2ndShareHolderGroupCommand);
            StoreCTransferToCommand = new RelayCommand(OnStoreCTransferToCommand);
            ChipTranConvertCommand = new RelayCommand(OnChipTranConvertCommand);
            ChipTranDiscountChipExchangeCommand = new RelayCommand(OnChipTranDiscountChipExchangeCommand);
            ChipTranCurrExchangeCommand = new RelayCommand(OnChipTranCurrExchangeCommand);
            AddNewAgentDocCommand = new RelayCommand(OnAddNewAgentDocCommand);
            AddNewAgentRelatedDocCommand = new RelayCommand(OnAddNewAgentRelatedDocCommand);
            EditAgentRelatedDocCommand = new RelayCommand<GetAgentContractLstResult>(OnEditAgentRelatedDocCommand);
            DeleteAgentDocCommand = new RelayCommand<GetDocumentByRefRidResult>(OnDeleteAgentDocCommand);
            DeleteAgentRelatedDocCommand = new RelayCommand<GetAgentContractLstResult>(OnDeleteAgentRelatedDocCommand);
            NextAgentPhotoCommand = new RelayCommand(OnNextAgentPhotoCommand);
            PreAgentPhotoCommand = new RelayCommand(OnPreAgentPhotoCommand);
            SearchTypeCommand = new RelayCommand(OnSearchTypeCommand);
            SearchTypeCommandV2 = new RelayCommand<object>((param) => OnSearchTypeCommand(param as string));
            RightBarClickCommand = new RelayCommand(OnRightBarClickCommand);
            TopBarClickCommand = new RelayCommand(OnTopBarClickCommand);
            Call_GroupMarkerInfoCommand = new RelayCommand(Call_GroupMarkerInfo);
            SwitchPageCommand = new RelayCommand(OnSwitchPageCommand);
            ShowMDBossTelNoCommand = new RelayCommand(OnShowMDBossTelNoCommand);
            ShowMDBossIDNoCommand = new RelayCommand(OnShowMDBossIDNoCommand);
            ShowIDNoCommand = new RelayCommand(OnIDNoCommand);
            ShowTelNoCommand = new RelayCommand(OnShowTelNoCommand);            
            ShowTelNoColumnCommand = new RelayCommand(OnShowTelNoColumnCommand);
            ShowAddressCommand = new RelayCommand(OnShowAddressCommand);
            Agent_SelectionChangedCommand = new RelayCommand(OnAgent_SelectionChanged);
            ShowECommunicationCommand = new RelayCommand(OnShowECommunicationCommand);
            ShowAgentFollowHistoryCommand = new RelayCommand(OnShowAgentFollowHistoryCommand);
            //OP#44927
            ShowHiddenPlay_WLCommand = new RelayCommand(OnShowHiddenPlay_WLCommand);
            ShowHiddenPlay_RbCommand = new RelayCommand(OnShowHiddenPlay_RbCommand);
            ShowHiddenPlay_CACommand = new RelayCommand(OnShowHiddenPlay_CACommand);

            AddNewVIPPersonCommand = new RelayCommand(OnAddNewVIPPerson);
            AddRollingCentreCommand = new RelayCommand(OnAddRollingCentreCommand);
            EditMDAgentCommand = new RelayCommand(OnEditMDAgent);
            EditAgentSMSTypeCommand = new RelayCommand(EditAgentSMSType);
            ShowIOURejectLogCommand = new RelayCommand(OnShowIOURejectLogCommand);
            ShowMemberIDTelNoCommand = new RelayCommand<object>((param) => OnShowMemberIDTelNoCommand(param));
            UnlockAgentIVRLockCommand = new RelayCommand(OnUnlockAgentIVRLockCommand);
            UnlockAgentAccLockCommand = new RelayCommand(OnUnlockAgentAccLockCommand);
            ExportCustWinLossCommand = new RelayCommand(OnExportCustWinLossCommand);
            //ShowMDBossDtlCommand = new RelayCommand(OnShowMDBossDtlCommand);
            Check_HeaderVis();
            ResetRemarkOptLstIsSelected();
            Messenger.Default.Register<MessengerAction>(this, OnReladData);
        }

        #region commands

        public RelayCommand EditAccountTypeCommand { get; private set; }
        public RelayCommand Call_FinancialCentreCommand { get; private set; }
        public RelayCommand Call_FinancialCentre_InactiveCommand { get; private set; }
        public RelayCommand ShowAdvButtonCommand { get; private set; }
        public RelayCommand<object> ShowDtl_Command { get; private set; }
        public RelayCommand<object> PopPageCommand { get; private set; }
        public RelayCommand<object> PopPage_BPlayCommand { get; private set; }
        public RelayCommand<object> PopPage_APlayCommand { get; private set; }
        public RelayCommand AuthCommand { get; private set; }
        public RelayCommand AddNewAgentRemarkHisCommand { get; private set; }
        public RelayCommand EditAgentCommand { get; private set; }
        public RelayCommand EditAgentExtCommand { get; private set; }
        public RelayCommand EditAgentExtMembershipCommand { get; private set; }

        public RelayCommand EditAgentIDCommand { get; private set; }
        public RelayCommand NewUnderAgentCommand { get; private set; }
        public RelayCommand NewAuthorizeCommand { get; private set; }
        public RelayCommand AddNewIOUCommand { get; private set; }
        public RelayCommand SettleTranCommand { get; private set; }
        public RelayCommand SettleTran_V3Command { get; private set; }
        public RelayCommand CreateLIMOBookingCommand { get; private set; }
        public RelayCommand AddNewExpCommand { get; private set; }
        public RelayCommand EditCreditCommand { get; private set; }
        public RelayCommand LatestSalaryCommand { get; private set; }
        public RelayCommand New2ndShareHolderGroupCommand { get; private set; }
        public RelayCommand StoreCTransferToCommand { get; private set; }
        public RelayCommand ChipTranConvertCommand { get; private set; }
        public RelayCommand ChipTranDiscountChipExchangeCommand { get; private set; }
        public RelayCommand ChipTranCurrExchangeCommand { get; private set; }
        public RelayCommand AddNewAgentDocCommand { get; private set; }
        public RelayCommand AddNewAgentRelatedDocCommand { get; private set; }
        public RelayCommand<GetAgentContractLstResult> EditAgentRelatedDocCommand { get; private set; }
        public RelayCommand<GetDocumentByRefRidResult> DeleteAgentDocCommand { get; private set; }
        public RelayCommand<GetAgentContractLstResult> DeleteAgentRelatedDocCommand { get; private set; }
        public RelayCommand NextAgentPhotoCommand { get; private set; }
        public RelayCommand PreAgentPhotoCommand { get; private set; }

        public RelayCommand SearchTypeCommand { get; private set; }
        public RelayCommand<object> SearchTypeCommandV2 { get; private set; }
        public RelayCommand RightBarClickCommand { get; private set; }
        public RelayCommand TopBarClickCommand { get; private set; }

        public RelayCommand Call_GroupMarkerInfoCommand { get; private set; }

        public RelayCommand SwitchPageCommand { get; private set; }
        public RelayCommand ShowMDBossTelNoCommand { get; private set; }
        public RelayCommand ShowMDBossIDNoCommand { get; private set; }
        public RelayCommand ShowIDNoCommand { get; private set; }
        public RelayCommand ShowTelNoCommand { get; private set; }
        public RelayCommand ShowAgentPhotoCommand { get; private set; }
        public RelayCommand ShowTelNoColumnCommand { get; private set; }

        public RelayCommand ShowAddressCommand { get; private set; }

        public RelayCommand ShowIVRStatusCommand { get; private set; }

        public RelayCommand Agent_SelectionChangedCommand { get; private set; }

        public RelayCommand ShowECommunicationCommand { get; private set; }

        public RelayCommand ShowAgentFollowHistoryCommand { get; private set; }
        //OP#44927
        public RelayCommand ShowHiddenPlay_WLCommand { get; private set; }
        public RelayCommand ShowHiddenPlay_RbCommand { get; private set; }
        public RelayCommand ShowHiddenPlay_CACommand { get; private set; }

        public RelayCommand ExportCustWinLossCommand { get; private set; }
        //public RelayCommand ShowMDBossDtlCommand { get; private set; }
        public RelayCommand AddRollingCentreCommand { get; private set; }
        public RelayCommand ShowIOURejectLogCommand { get; private set; }

        public RelayCommand EditMDAgentCommand { get; private set; }

        public RelayCommand EditAgentSMSTypeCommand { get; private set; }

        public RelayCommand UnlockAgentIVRLockCommand { get; private set; }

        public RelayCommand UnlockAgentAccLockCommand { get; private set; }

        public RelayCommand<object> ShowMemberIDTelNoCommand { get; private set; }

        private ICommand __RemarkHisListCommand;

        public ICommand RemarkHisListCommand {
            get {
                if (__RemarkHisListCommand == null) {
                    __RemarkHisListCommand = new RelayCommand(OnRemarkHisListCommand);
                }
                return __RemarkHisListCommand;
            }
        }

        private ICommand __SearchAgentSummaryRollingAmt;

        public ICommand SearchAgentSummaryRollingAmt {
            get {
                if (__SearchAgentSummaryRollingAmt == null)
                    __SearchAgentSummaryRollingAmt = new RelayCommand(Load_AgentRollingAmt);
                return __SearchAgentSummaryRollingAmt;
            }
        }

        private ICommand _editAuthGrid;

        public ICommand editAuthGrid {
            get {
                if (_editAuthGrid == null) {
                    _editAuthGrid = new RelayCommand<object>((param) => EditAuthData(param));
                }
                return _editAuthGrid;
            }
        }

        private ICommand _editRemarkHisGrid;

        public ICommand editRemarkHisGrid {
            get {
                if (_editRemarkHisGrid == null) {
                    _editRemarkHisGrid = new RelayCommand<object>((param) => EditRemarkHisData(param));
                }
                return _editRemarkHisGrid;
            }
        }

        private ICommand _remarkHisSelectedChanged;

        public ICommand RemarkHisSelectedChanged {
            get {
                if (_remarkHisSelectedChanged == null) {
                    _remarkHisSelectedChanged = new RelayCommand(() => OnRemarkHisSelectedChangedData());
                }
                return _remarkHisSelectedChanged;
            }
        }

        private ICommand _downLoadAgentDocCommand;

        public ICommand DownLoadAgentDocCommand {
            get {
                if (_downLoadAgentDocCommand == null) {
                    _downLoadAgentDocCommand = new RelayCommand<GetDocumentByRefRidResult>((param) => OnDownLoadAgentDocCommand(param));
                }
                return _downLoadAgentDocCommand;
            }
        }

        private ICommand _downLoadAgentRelatedDocCommand;
        public ICommand DownLoadAgentRelatedDocCommand {
            get {
                if (_downLoadAgentRelatedDocCommand == null) {
                    _downLoadAgentRelatedDocCommand = new RelayCommand<GetAgentContractLstResult>((param) => OnDownLoadAgentRelatedDocCommand(param));
                }
                return _downLoadAgentRelatedDocCommand;
            }
        }

        private ICommand _searchAgentCardCommand;

        public ICommand SearchAgentCardCommand {
            get {
                if (_searchAgentCardCommand == null) {
                    _searchAgentCardCommand = new RelayCommand(() => OnSearchAgentCardCommand());
                }
                return _searchAgentCardCommand;
            }
        }

        private ICommand _searchSunPosExpCommand;

        public ICommand SearchSunPosExpCommand {
            get {
                if (_searchSunPosExpCommand == null) {
                    _searchSunPosExpCommand = new RelayCommand(() => OnSearchSunPosExpCommand());
                }
                return _searchSunPosExpCommand;
            }
        }

        private ICommand __Set_AgentRelate;
        public ICommand Set_AgentRelate {
            get {
                if (__Set_AgentRelate == null) {
                    __Set_AgentRelate = new RelayCommand(() => Set_AgentRelation('N'));
                }
                return __Set_AgentRelate;
            }
        }

        private ICommand __Set_AgentRelate_Other;
        public ICommand Set_AgentRelate_Other {
            get {
                if (__Set_AgentRelate_Other == null) {
                    __Set_AgentRelate_Other = new RelayCommand(() => Set_AgentRelation('Y'));
                }
                return __Set_AgentRelate_Other;
            }
        }

        private ICommand __dialCommand;
        public ICommand DialCommand {
            get {
                if (__dialCommand == null) {
                    __dialCommand = new RelayCommand<object>((param) => OnDialCommand(param));
                }
                return __dialCommand;
            }
        }

        private ICommand __AgentAuth_SelectionChangedCommand;
        public ICommand AgentAuth_SelectionChangedCommand {
            get {
                if (__AgentAuth_SelectionChangedCommand == null) {
                    __AgentAuth_SelectionChangedCommand = new RelayCommand<GetAgentSummary_AgentAuthResult>((param) => AgentAuth_SelectionChanged(param));
                }
                return __AgentAuth_SelectionChangedCommand;
            }
        }

        public RelayCommand AddNewVIPPersonCommand { get; private set; }

        private ICommand _TranslateCommand;

        public ICommand TranslateCommand {
            get {
                if (_TranslateCommand == null) {
                    _TranslateCommand = new RelayCommand<object>((param) => TranslateData(param));
                }
                return _TranslateCommand;
            }
        }
        #endregion commands

        #region getters and setters
        private long? __BaseUpdateUserRID;
        public long? BaseUpdateUserRID { get { return __BaseUpdateUserRID; } set { Set(() => BaseUpdateUserRID, ref __BaseUpdateUserRID, value); } }


        private bool __IsReturnIOUNotify = false;
        public bool IsReturnIOUNotify {
            get {
                return __IsReturnIOUNotify;
            }
            set {
                Set(() => IsReturnIOUNotify, ref __IsReturnIOUNotify, value);
            }
        }

        private bool __IsChipBNotify = false;
        public bool IsChipBNotify {
            get {
                return __IsChipBNotify;
            }
            set {
                Set(() => IsChipBNotify, ref __IsChipBNotify, value);
            }
        }

        private bool __IsBeforeMarkerNotify = false;
        public bool IsBeforeMarkerNotify {
            get {
                return __IsBeforeMarkerNotify;
            }
            set {
                Set(() => IsBeforeMarkerNotify, ref __IsBeforeMarkerNotify, value);
            }
        }

        private string __SelectedCurrency = "HKD";
        public string SelectedCurrency {
            get {
                return __SelectedCurrency;
            }
            set {
                Set(() => SelectedCurrency, ref __SelectedCurrency, value);
                __SelectedCurrencyCHINESE = Share.Global.OptionLst.CurrCodeLst.Options.Where(p => p.Key == value.ToString()).Select(p => p.Title).FirstOrDefault() ?? string.Empty;
                Load_AgentSummary_CreditInfo_V3(__SelectedCurrency);
            }
        }

        private string __SelectedCurrencyCHINESE = "港幣";
        public string SelectedCurrencyCHINESE { get { return __SelectedCurrencyCHINESE; } set { Set(() => SelectedCurrencyCHINESE, ref __SelectedCurrencyCHINESE, value); } }


        private string __AgentCode;
        public string AgentCode { get { return __AgentCode; } set { Set(() => AgentCode, ref __AgentCode, value); } }

        private string __AgentCodeIn;
        public string AgentCodeIn { get { return __AgentCodeIn; } set { Set(() => AgentCodeIn, ref __AgentCodeIn, value); ReloadAgentSummaryHtml(); } }

        private bool __showCRMRightBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMRightBar { get { return ShowCRMBar && __showCRMRightBar; } set { Set(() => ShowCRMRightBar, ref __showCRMRightBar, value); } }

        private bool __showCRMTopBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMTopBar { get { return ShowCRMBar && __showCRMTopBar; } set { Set(() => ShowCRMTopBar, ref __showCRMTopBar, value); } }

        private bool __showCRMBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMBar { get { return SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_SHOW_URL" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() == "Y" && __showCRMBar == true; } }


        private bool __showCRMRightBarV2 = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMRightBarV2 { get { return IsCRMBarV2 == "Y" && __showCRMRightBarV2; } set { Set(() => ShowCRMRightBarV2, ref __showCRMRightBarV2, value); } }

        private bool __showCRMTopBarV2 = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMTopBarV2 { get { return IsCRMBarV2 == "Y" && __showCRMTopBarV2; } set { Set(() => ShowCRMTopBarV2, ref __showCRMTopBarV2, value); } }

        public string IsCRMBarV2 { get { return SysInfo.mSysTable.Where(x => x.wItemCode == "IS_CRM_BAR_V2" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? ""; } }

        private bool __VisSwitchPageBtn = false;
        public bool VisSwitchPageBtn { get { return !string.IsNullOrEmpty(SysInfo.mSysTable.Where(x => x.wItemCode == "IS_SHOW_CRM_DASHBOARD" && x.wType == "SYS" && x.wValue == "Y").Select(s => s.wValue).FirstOrDefault() ?? "") && !base.IsPopup; } }

        private bool _wRbStanda = true;
        public bool wRbStanda {
            get { return _wRbStanda; }
            set {
                Set(() => wRbStanda, ref _wRbStanda, value);
            }
        }

        private bool _wRbNameShow = false;
        public bool wRbNameShow {
            get { return _wRbNameShow; }
            set {
                Set(() => wRbNameShow, ref _wRbNameShow, value);
            }
        }

        //private string __CRM_RightBarHtml;

        //public string CRM_RightBarHtml {
        //    get { return __CRM_RightBarHtml; }
        //    set { Set(() => CRM_RightBarHtml, ref __CRM_RightBarHtml, value); }
        //}

        //private string __CRM_TopBarHtml;

        //public string CRM_TopBarHtml {
        //    get { return __CRM_TopBarHtml; }
        //    set { Set(() => CRM_TopBarHtml, ref __CRM_TopBarHtml, value); }
        //}

        private string __CRM_RightBarURL;

        public string CRM_RightBarURL {
            get { return __CRM_RightBarURL; }
            set { Set(() => CRM_RightBarURL, ref __CRM_RightBarURL, value); }
        }

        private string __CRM_TopBarURL;

        public string CRM_TopBarURL {
            get { return __CRM_TopBarURL; }
            set { Set(() => CRM_TopBarURL, ref __CRM_TopBarURL, value); }
        }

        private string __PlayMethod;

        public string PlayMethod {
            get {
                if (__PlayMethod == null) {
                    __PlayMethod = string.Empty;
                }
                return __PlayMethod;
            }
            set { Set(() => PlayMethod, ref __PlayMethod, value); }
        }


        private string __ProgramRolling = "N";

        public string ProgramRolling {
            get {
                if (__ProgramRolling == null) {
                    __ProgramRolling = string.Empty;
                }
                return __ProgramRolling;
            }
            set { Set(() => ProgramRolling, ref __ProgramRolling, value); }
        }

        //2019-10-17 OP#34202 [新會籍] 消費信用額 Add 消費信用總額 
        public string __ExpCreditTotalAmt;
        public string ExpCreditTotalAmt {
            get { return __ExpCreditTotalAmt; }
            set {
                Set(() => ExpCreditTotalAmt, ref __ExpCreditTotalAmt, value);
            }
        }

        private GetCreditControlAgentResult __CreditControlAgent;
        public GetCreditControlAgentResult CreditControlAgent {
            get { return __CreditControlAgent; }
            set { Set(() => CreditControlAgent, ref __CreditControlAgent, value); }
        }

        private ObservableCollection<Base.BaseService.GetAgentRelation_DisplayResult> __RelateAgentData;
        public ObservableCollection<Base.BaseService.GetAgentRelation_DisplayResult> RelateAgentData {
            get { return __RelateAgentData; }
            set {
                Set(() => RelateAgentData, ref __RelateAgentData, value);
            }
        }

        private ObservableCollection<Base.BaseService.GetAgentRelation_DisplayResult> __RelateAgent_OtherData;
        public ObservableCollection<Base.BaseService.GetAgentRelation_DisplayResult> RelateAgent_OtherData {
            get { return __RelateAgent_OtherData; }
            set { Set(() => RelateAgent_OtherData, ref __RelateAgent_OtherData, value); }
        }

        public GetAgentSummaryRt GetAgentSummaryRt {
            get { return __getAgentSummaryRt; }
            // private set {
            set {
                Set(() => GetAgentSummaryRt, ref __getAgentSummaryRt, value);
            }
        }

        public GetAgentByAgentCodeRt GetAgentByAgentCodeRt {
            get { return __getAgentByAgentCodeRt; }
            private set {
                Set(() => GetAgentByAgentCodeRt, ref __getAgentByAgentCodeRt, value);
            }
        }

        // Header Agent Data
        public GetAgentSummaryResult AgentSummaryData {
            get {
                if (__agentSummaryData == null)
                    __agentSummaryData = new GetAgentSummaryResult();

                return __agentSummaryData;
            }
            private set {
                Set(() => AgentSummaryData, ref __agentSummaryData, value);

                if (value != null) {
                    ShowUpLvlShare = value.wUpLvCapitalAmt > 0;
                    ShowUpLvlShareInt = value.wUpLvMthInterestAmt > 0;
                    ShowUpLvlNew = System.DateTime.UtcNow.AddHours(8).Subtract((value.wUpLvCreateDate ?? DateTime.Now)).Days < 15;
                    ShowUpLvlHighDeposit = !string.IsNullOrWhiteSpace(value.wHighDepositLvlUpLv); //(value.wUpLvStoreCashChip + value.wMthInterestAmt) >= 10000000;
                    ShowAccountType = !string.IsNullOrEmpty(value.wAccountType);
                    ShowAccountType = BaseIsTelB ? false : ShowAccountType;
                    ShowShare = (value.wCapitalAmt > 0);
                    ShowShareInt = (value.wMthInterestAmt > 0);
                    ShowNew = (System.DateTime.UtcNow.AddHours(8).Subtract(value.wCreateDate).Days < 15);
                    //ShowHighDeposit = ((value.wGrpTotAmt_Cash + value.wMthInterestAmt) >= 10000000);
                    ShowHighDeposit = !string.IsNullOrWhiteSpace(value.wHighDepositLvl);  //2019-10-24,OP#34362,查數易添加大額，高額，巨額 label
                    ShowMarketLevelType = (value.wMarketLevelType != "EMPTY");
                    ShowLevelType = (!string.IsNullOrEmpty(value.wLevelType));
                    ShowAgentType = (!string.IsNullOrEmpty(value.wAgentType));
                    ShowAgentTypeV2 = (SysInfo.GetLoginInfoSysParam("IS_AGENTTYPE_V2", "") == "Y");
                    ShowPatron = (value.wIsPatron == 'Y');

                    if (value.wHasIVRPwd == "N") {
                        ShowMessage(DialogType.Caution, Lang.msgInfoAgentHasNoIVRPwd);
                    }
                    //ShowAgentRating = (value.IsShowAgentRatingInfo == true)

                    Messenger.Default.Send(new Base.Model.AgentNavigateHistoryRefreshMessage {
                        pAgentCode = GetAgentSummaryRt != null ? GetAgentSummaryRt.pAgentCode : value.wAgentCode
                    });

                    RaisePropertyChanged("VisFinancialCentre_active");
                    RaisePropertyChanged("VisFinancialCentre_Inactive");
                }
            }
        }

        public GetAgentExpCreditResult AgentgentExpCreditData {
            get {
                if (__agentgentExpCreditData == null)
                    __agentgentExpCreditData = new GetAgentExpCreditResult();

                return __agentgentExpCreditData;
            }
            set {
                Set(() => AgentgentExpCreditData, ref __agentgentExpCreditData, value);
            }
        }


        private GetAgentPointExpCreditResult _AgentPointExpCreditData;
        public GetAgentPointExpCreditResult AgentPointExpCreditData {
            get {
                return _AgentPointExpCreditData;
            }
            set {
                Set(() => AgentPointExpCreditData, ref _AgentPointExpCreditData, value);
            }
        }


        public List<GetAgentFollowGroupDetailResult> MainResponseStaffLst {
            get {
                return __MainResponseStaffLst;
            }
            private set {
                Set(() => MainResponseStaffLst, ref __MainResponseStaffLst, value);
            }
        }

        public List<GetAgentFollowGroupDetailResult> BdGroupLst {
            get {
                return __BdGroupLst;
            }
            private set {
                Set(() => BdGroupLst, ref __BdGroupLst, value);
            }
        }

        public List<GetAgentFollowGroupDetailResult> MarketResponseStaffLst {
            get {
                return __MarketResponseStaffLst;
            }
            private set {
                Set(() => MarketResponseStaffLst, ref __MarketResponseStaffLst, value);
            }
        }

        public List<GetAgentFollowGroupDetailResult> OverseaResponseStaffLst {
            get {
                return __OverseaResponseStaffLst;
            }
            private set {
                Set(() => OverseaResponseStaffLst, ref __OverseaResponseStaffLst, value);
            }
        }

        private GetAgentSummary_MDBossResult __AgentSummary_MDBoss;
        public GetAgentSummary_MDBossResult AgentSummary_MDBoss {
            get { return __AgentSummary_MDBoss; }
            set { Set(() => AgentSummary_MDBoss, ref __AgentSummary_MDBoss, value); }
        }

        private UcAgentCreditLabelViewModel __UcAgentCreditLabelVM;

        public UcAgentCreditLabelViewModel UcAgentCreditLabelVM {
            get {
                if (__UcAgentCreditLabelVM == null)
                    __UcAgentCreditLabelVM = new UcAgentCreditLabelViewModel();
                return __UcAgentCreditLabelVM;
            }
        }

        private UcDataSummaryByPeriodViewModel _UcDataSummaryByPeriodVM_Iou;

        public UcDataSummaryByPeriodViewModel UcDataSummaryByPeriodVM_Iou {
            get {
                if (_UcDataSummaryByPeriodVM_Iou == null) {
                    _UcDataSummaryByPeriodVM_Iou = new UcDataSummaryByPeriodViewModel();
                    _UcDataSummaryByPeriodVM_Iou.Type = "IOU";
                }
                return _UcDataSummaryByPeriodVM_Iou;
            }
        }

        private UcDataSummaryByPeriodViewModel _UcDataSummaryByPeriodVM_Rolling;

        public UcDataSummaryByPeriodViewModel UcDataSummaryByPeriodVM_Rolling {
            get {
                if (_UcDataSummaryByPeriodVM_Rolling == null) {
                    _UcDataSummaryByPeriodVM_Rolling = new UcDataSummaryByPeriodViewModel();
                    _UcDataSummaryByPeriodVM_Rolling.Type = "ROLLING";
                }
                return _UcDataSummaryByPeriodVM_Rolling;
            }
        }

        private UcAgentLabelViewModel __UcAgentLabelVM;

        public UcAgentLabelViewModel UcAgentLabelVM {
            get {
                if (__UcAgentLabelVM == null) {
                    __UcAgentLabelVM = new UcAgentLabelViewModel();
                    __UcAgentLabelVM.PropertyChanged += __UcAgentLabelVM_PropertyChanged;
                }
                return __UcAgentLabelVM;
            }
        }

        private void __UcAgentLabelVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            switch (e.PropertyName) {
                case "AgentLabelList":

                    if (__UcAgentLabelVM.AgentLabelList != null) {
                        //現金客 不能於查數易即出..改為一條龍離場即出
                        //離場即出只限澳門
                        if ((__UcAgentLabelVM.AgentLabelList.Where(q => q.wLabel == "CASHCUST").Count() > 0) &&
                            (__UcAgentLabelVM.AgentLabelList.Where(q => q.wLabel == "CASHCUST_MTH").Count() == 0) &&
                            LoginInfo.wCompLocationGrp == "mac01") {
                            VisSettleTranInstant_V3 = Visibility.Collapsed;
                        }
                    }
                    break;
                default:
                    break;
            }
        }

        private UcAgentLabelMDViewModel __UcAgentLabelMDViewModel;
        public UcAgentLabelMDViewModel UcAgentLabelMDViewModel {
            get {
                if (__UcAgentLabelMDViewModel == null) {
                    __UcAgentLabelMDViewModel = new UcAgentLabelMDViewModel();
                    __UcAgentLabelMDViewModel.wFunctionCd = ViewModelCode.AGENT_SUMMARY;
                }
                return __UcAgentLabelMDViewModel;
            }
        }

        private UcAgentLabelViewModel __UcAgentLabel_MDRecoverVM;

        public UcAgentLabelViewModel UcAgentLabel_MDRecoverVM {
            get {
                if (__UcAgentLabel_MDRecoverVM == null) {
                    __UcAgentLabel_MDRecoverVM = new UcAgentLabelViewModel();
                }
                return __UcAgentLabel_MDRecoverVM;
            }
        }

        private UcPhotoViewModel __ucAgentPhotoVM;

        public UcPhotoViewModel UcAgentPhotoVM {
            get {
                if (__ucAgentPhotoVM == null) {
                    __ucAgentPhotoVM = new UcPhotoViewModel(Lang.txtUploadPhoto, FileCategory.AGENT.ToString(), "mAgent", null, FileType.PHOTO.ToString(), false, true, true, "查數易 - 相片", ViewModelCode.AGENT_SUMMARY);
                    __ucAgentPhotoVM.borderThickness = 0;
                    __ucAgentPhotoVM.IsUseWaterMark = true;
                    __ucAgentPhotoVM.IsShowDefaultPhoto = true;
                    __ucAgentPhotoVM.PropertyChanged += _UcAgentPhotoVM_PropertyChanged;
                }
                return __ucAgentPhotoVM;
            }
        }

        private void _UcAgentPhotoVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wPhoto" && UcAgentPhotoVM.wPhoto != null) {
                if (!IsAgentDocChangePhoto) {
                    IsShowAgentDocDtl = false;
                }
                IsAgentDocChangePhoto = false;
            }
        }

        private UcPhotoViewModel __ucAgentIDVM;

        public UcPhotoViewModel UcAgentIDVM {
            get {
                if (__ucAgentIDVM == null) {
                    __ucAgentIDVM = new UcPhotoViewModel(Lang.txtUploadID, FileCategory.AGENT.ToString(), "mAgent", null, FileType.ID.ToString(), false, true, true, "查數易 - 身份證", ViewModelCode.AGENT_SUMMARY);
                    __ucAgentIDVM.borderThickness = 0;
                    __ucAgentIDVM.IsShowDefaultPhoto = true;
                    __ucAgentIDVM.IsUseWaterMark = true;
                    __ucAgentIDVM.PropertyChanged += _UcAgentIDVM_PropertyChanged;
                }
                return __ucAgentIDVM;
            }
        }

        private void _UcAgentIDVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wPhoto" && UcAgentIDVM.wPhoto != null) {
                if (!IsAgentDocChangeID) {
                    IsShowAgentDocDtl = false;
                }
                IsAgentDocChangeID = false;
            }
        }

        private UcPhotoViewModel __ucAgentPassportVM;

        public UcPhotoViewModel UcAgentPassportVM {
            get {
                if (__ucAgentPassportVM == null) {
                    __ucAgentPassportVM = new UcPhotoViewModel(Lang.txtUploadPassport, FileCategory.AGENT.ToString(), "mAgent", null, FileType.PASSPORT.ToString(), false, true, true, "查數易 - 護照", ViewModelCode.AGENT_SUMMARY);
                    __ucAgentPassportVM.borderThickness = 0;
                    __ucAgentPassportVM.IsUseWaterMark = true;
                    __ucAgentPassportVM.IsShowDefaultPhoto = true;
                    __ucAgentPassportVM.PropertyChanged += _UcAgentPassportVM_PropertyChanged;
                }
                return __ucAgentPassportVM;
            }
        }

        private void _UcAgentPassportVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wPhoto" && UcAgentPassportVM.wPhoto != null) {
                if (!IsAgentDocChangePassport) {
                    IsShowAgentDocDtl = false;
                }
                IsAgentDocChangePassport = false;
            }
        }

        private UcPhotoViewModel __ucAgentApplicationVM;

        public UcPhotoViewModel UcAgentApplicationVM {
            get {
                if (__ucAgentApplicationVM == null) {
                    __ucAgentApplicationVM = new UcPhotoViewModel(Lang.txtUploadAppForm, FileCategory.AGENT.ToString(), "mAgent", null, FileType.APPLICATION.ToString(), false, true, true, "查數易 - 申請表", ViewModelCode.AGENT_SUMMARY);
                    __ucAgentApplicationVM.borderThickness = 0;
                    __ucAgentApplicationVM.IsShowDefaultPhoto = true;
                    __ucAgentApplicationVM.IsUseWaterMark = true;
                    __ucAgentApplicationVM.PropertyChanged += _UcAgentApplicationVM_PropertyChanged;
                }
                return __ucAgentApplicationVM;
            }
        }

        private void _UcAgentApplicationVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wPhoto" && UcAgentApplicationVM.wPhoto != null) {
                if (!IsAgentDocChangeApplicaion) {
                    IsShowAgentDocDtl = false;
                }
                IsAgentDocChangeApplicaion = false;
            }
        }

        private UcPhotoViewModel __ucAgentSignatureVM;

        public UcPhotoViewModel UcAgentSignatureVM {
            get {
                if (__ucAgentSignatureVM == null) {
                    __ucAgentSignatureVM = new UcPhotoViewModel(Lang.txtUploadSignature, FileCategory.AGENT.ToString(), "mAgent", null, FileType.SIGNATURE.ToString(), false, true, true, "查數易 - 簽名", ViewModelCode.AGENT_SUMMARY);
                    __ucAgentSignatureVM.borderThickness = 0;
                    __ucAgentSignatureVM.IsShowDefaultPhoto = true;
                    __ucAgentSignatureVM.IsUseWaterMark = true;
                    __ucAgentSignatureVM.PropertyChanged += _UcAgentSignatureVM_PropertyChanged;
                }
                return __ucAgentSignatureVM;
            }
        }

        private void _UcAgentSignatureVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wPhoto" && UcAgentSignatureVM.wPhoto != null) {
                if (!IsAgentDocChangeSignature) {
                    IsShowAgentDocDtl = false;
                }
                IsAgentDocChangeSignature = false;
            }
        }

        private UcPhotoViewModel __ucPhotoVM;

        public UcPhotoViewModel UcPhotoVM {
            get {
                return __ucPhotoVM;
            }
            set {
                Set(() => UcPhotoVM, ref __ucPhotoVM, value);
            }
        }

        //Application  Signature

        private List<UcPhotoViewModel> __ucPhotoVMLst;

        public List<UcPhotoViewModel> UcPhotoVMLst {
            get {
                if (__ucPhotoVMLst == null) {
                    __ucPhotoVMLst = new List<UcPhotoViewModel>();
                    __ucPhotoVMLst.Add(UcAgentIDVM);
                    __ucPhotoVMLst.Add(UcAgentPassportVM);
                    __ucPhotoVMLst.Add(UcAgentPhotoVM);
                    __ucPhotoVMLst.Add(UcAgentApplicationVM);
                    __ucPhotoVMLst.Add(UcAgentSignatureVM);
                }
                return __ucPhotoVMLst;
            }
        }


        private UcPhotoViewModel __ucPhotoVM_MDBoss;

        public UcPhotoViewModel UcPhotoVM_MDBoss {
            get {
                if (__ucPhotoVM_MDBoss == null) {
                    __ucPhotoVM_MDBoss = new UcPhotoViewModel(Lang.txtUploadID, FileCategory.AGENT.ToString(), "mAgent", null, FileType.PHOTO.ToString(), true, true, true, "查數易 - 幕老", ViewModelCode.AGENT_SUMMARY);
                    __ucPhotoVM_MDBoss.borderThickness = 0;
                    __ucPhotoVM_MDBoss.IsShowDefaultPhoto = true;
                }
                return __ucPhotoVM_MDBoss;
            }
        }

        //集團概況
        private UcCompanyViewModel _UcCompAllStatusVM;

        public UcCompanyViewModel UcCompAllStatusVM {
            get {
                if (_UcCompAllStatusVM == null) {
                    _UcCompAllStatusVM = new UcCompanyViewModel();
                    _UcCompAllStatusVM.IsShowCurrCode = false;
                    _UcCompAllStatusVM.IsShowComp = false;
                    _UcCompAllStatusVM.wLocationText = Lang.txtArea;
                    _UcCompAllStatusVM.wCompNo = 0;
                    _UcCompAllStatusVM.wCageCodeIn = "";
                    _UcCompAllStatusVM.PropertyChanged += _UcCompAllStatusVM_PropertyChanged;
                }
                return _UcCompAllStatusVM;
            }
        }

        //積分概況
        private UcCreditDescViewModel _UcCreditDescVM;

        public UcCreditDescViewModel UcCreditDescVM {
            get {
                if (_UcCreditDescVM == null) {
                    _UcCreditDescVM = new UcCreditDescViewModel();
                    _UcCreditDescVM.PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));
                    _UcCreditDescVM.SearchLabelCommand = new RelayCommand<string[]>((param) => OnSearchLabelCommand(param));  //2019-05-29 OP#28413,月結按XXX，轉移到積分概況顯示
                }
                return _UcCreditDescVM;
            }
        }

        //private UcCRMTopBarViewModel _UcCRMTopBarVM;

        //public UcCRMTopBarViewModel UcCRMTopBarVM {
        //    get {
        //        if (_UcCRMTopBarVM == null) {
        //            _UcCRMTopBarVM = new UcCRMTopBarViewModel();
        //        }
        //        return _UcCRMTopBarVM;
        //    }
        //}

        //private UcCRMRightBarViewModel _UcCRMRightBarVM;

        //public UcCRMRightBarViewModel UcCRMRightBarVM {
        //    get {
        //        if (_UcCRMRightBarVM == null) {
        //            _UcCRMRightBarVM = new UcCRMRightBarViewModel();
        //        }
        //        return _UcCRMRightBarVM;
        //    }
        //}

        private string _btnDLAgentExpCredit = Lang.wDLAgentExpCredit;

        public string btnDLAgentExpCredit {
            get {
                return _btnDLAgentExpCredit;
            }
            set {
                if (value != _btnDLAgentExpCredit) {
                    _btnDLAgentExpCredit = value;
                    RaisePropertyChanged("btnDLAgentExpCredit");
                }
            }
        }

        private string __ShowLst;

        public string ShowLst {
            get { return __ShowLst; }
            set {
                Set(() => ShowLst, ref __ShowLst, value);

                ReloadShowLst();
            }
        }

        private string __wAgentTypeV2;

        public string wAgentTypeV2 {
            get { return __wAgentTypeV2; }
            set {
                Set(() => wAgentTypeV2, ref __wAgentTypeV2, value);
            }
        }

        private void _UcCompAllStatusVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedCompany":
                case "SelectedLocation":
                    Load_AgentSummary_CompAll();
                    RaisePropertyChanged("IsShowSCC_Bal_after");
                    break;
            }
        }

        public ObservableCollection<GetAgentSummary_AgentAuthResult> AgentAuthByCodeInDataList {
            get { return __agentAuthByCodeInDataList; }
            private set {
                Set(() => AgentAuthByCodeInDataList, ref __agentAuthByCodeInDataList, value);
            }
        }

        private bool __showAgentSummaryAuthButton = true;

        public bool ShowAgentSummaryAuthButton {
            get { return __showAgentSummaryAuthButton; }
            set { Set(() => ShowAgentSummaryAuthButton, ref __showAgentSummaryAuthButton, value); }
        }

        private bool __showAgentSummaryAuthButton_ADV = false;

        public bool ShowAgentSummaryAuthButton_ADV {
            get { return __showAgentSummaryAuthButton_ADV; }
            set {
                Set(() => HeaderHeight, ref __headerHeight, value ? 70 : 40);
                Set(() => ShowAgentSummaryAuthButton_ADV, ref __showAgentSummaryAuthButton_ADV, value);
            }
        }

        private bool __showUpLvlShare = true;

        public bool ShowUpLvlShare {
            get { return __showUpLvlShare; }
            set { Set(() => ShowUpLvlShare, ref __showUpLvlShare, value); }
        }

        private bool __showUpLvlShareInt = true;

        public bool ShowUpLvlShareInt {
            get { return __showUpLvlShareInt; }
            set { Set(() => ShowUpLvlShareInt, ref __showUpLvlShareInt, value); }
        }

        private bool __showUpLvlNew = true;

        public bool ShowUpLvlNew {
            get { return __showUpLvlNew; }
            set { Set(() => ShowUpLvlNew, ref __showUpLvlNew, value); }
        }

        private bool __showUpLvlHighDeposit = true;

        public bool ShowUpLvlHighDeposit {
            get { return __showUpLvlHighDeposit; }
            set { Set(() => ShowUpLvlHighDeposit, ref __showUpLvlHighDeposit, value); }
        }

        /// <summary>
        /// Account Type
        /// </summary>
        private bool __showAccountType = true;

        public bool ShowAccountType {
            get { return __showAccountType; }
            set { Set(() => ShowAccountType, ref __showAccountType, value); }
        }

        /// <summary>
        /// Account Type -- Share
        /// </summary>
        private bool __showShare = true;

        public bool ShowShare {
            get { return __showShare; }
            set { Set(() => ShowShare, ref __showShare, value); }
        }

        /// <summary>
        /// Account Type -- ShareInt
        /// </summary>
        private bool __showShareInt = true;

        public bool ShowShareInt {
            get { return __showShareInt; }
            set { Set(() => ShowShareInt, ref __showShareInt, value); }
        }

        /// <summary>
        /// Account Type -- New
        /// </summary>
        private bool __showNew = true;

        public bool ShowNew {
            get { return __showNew; }
            set { Set(() => ShowNew, ref __showNew, value); }
        }

        private bool __showMarketLevelType = true;

        public bool ShowMarketLevelType {
            get { return __showMarketLevelType; }
            set { Set(() => ShowMarketLevelType, ref __showMarketLevelType, value); }
        }

        /// <summary>
        /// Account Type -- High Deposit
        /// </summary>
        private bool __showHighDeposit = true;

        public bool ShowHighDeposit {
            get { return __showHighDeposit; }
            set { Set(() => ShowHighDeposit, ref __showHighDeposit, value); }
        }

        private bool __showLevelType = true;

        public bool ShowLevelType {
            get { return __showLevelType; }
            set { Set(() => ShowLevelType, ref __showLevelType, value); }
        }

        private bool __showAgentType = true;

        public bool ShowAgentType {
            get { return __showAgentType; }
            set { Set(() => ShowAgentType, ref __showAgentType, value); }
        }

        private bool __showAgentTypeV2 = true;

        public bool ShowAgentTypeV2 {
            get { return __showAgentTypeV2; }
            set { Set(() => ShowAgentTypeV2, ref __showAgentTypeV2, value); }
        }

        private bool __showPatron = true;

        public bool ShowPatron {
            get { return __showPatron; }
            set { Set(() => ShowPatron, ref __showPatron, value); }
        }

        private bool __showMDBoss = false;

        public bool ShowMDBoss {
            get { return __showMDBoss; }
            set { Set(() => ShowMDBoss, ref __showMDBoss, value); }
        }


        private bool __showMDBossDtl = false;

        public bool ShowMDBossDtl {
            get { return __showMDBossDtl; }
            set { Set(() => ShowMDBossDtl, ref __showMDBossDtl, value); }
        }

        private bool __selectedIOUTraceIncl_IOU = true;

        public bool SelectedIOUTraceIncl_IOU {
            get {
                bool _rtn = __selectedIOUTraceIncl_IOU;
                if (AgentSummaryData.wType == "AGENT") {
                    //_rtn = !(AcsUtils.GetLoginInfoCtrlParam("SHR_MODE") == "Y" && __wAgentLevel == "1");
                }
                return _rtn;
            }
            set { Set(() => SelectedIOUTraceIncl_IOU, ref __selectedIOUTraceIncl_IOU, value); }
        }

        private bool __selectedIOUTraceIncl_CashIOU = true;

        public bool SelectedIOUTraceIncl_CashIOU {
            get {
                bool _rtn = __selectedIOUTraceIncl_CashIOU;
                if (AgentSummaryData.wType == "AGENT") {
                    //_rtn = !(AcsUtils.GetLoginInfoCtrlParam("SHR_MODE") == "Y" && __wAgentLevel == "1");
                }
                return _rtn;
            }
            set { Set(() => SelectedIOUTraceIncl_CashIOU, ref __selectedIOUTraceIncl_CashIOU, value); }
        }

        private bool __selectedIOUTraceIncl_Operate = true;

        public bool SelectedIOUTraceIncl_Operate {
            get {
                bool _rtn = __selectedIOUTraceIncl_Operate;
                if (AgentSummaryData.wType == "AGENT") {
                    //_rtn = !(AcsUtils.GetLoginInfoCtrlParam("SHR_MODE") == "Y" && __wAgentLevel == "1");
                }
                return _rtn;
            }
            set { Set(() => SelectedIOUTraceIncl_Operate, ref __selectedIOUTraceIncl_Operate, value); }
        }

        private bool __selectedIOUTraceIncl_Foreign = true;

        public bool SelectedIOUTraceIncl_Foreign {
            get {
                bool _rtn = __selectedIOUTraceIncl_Foreign;
                if (AgentSummaryData.wType == "AGENT") {
                    //_rtn = !(AcsUtils.GetLoginInfoCtrlParam("SHR_MODE") == "Y" && __wAgentLevel == "1");
                }
                return _rtn;
            }
            set { Set(() => SelectedIOUTraceIncl_Foreign, ref __selectedIOUTraceIncl_Foreign, value); }
        }

        private bool __show2ndShareHolderIOU = true;

        public bool Show2ndShareHolderIOU {
            get {
                bool _rtn = __show2ndShareHolderIOU;
                if (AgentSummaryData.wType == "AGENT") {
                    //_rtn = !(AcsUtils.GetLoginInfoCtrlParam("SHR_MODE") == "Y" && __wAgentLevel == "1");
                }
                return _rtn;
            }
            set { Set(() => Show2ndShareHolderIOU, ref __show2ndShareHolderIOU, value); }
        }
        private bool __IsDashboardPopUp = false;
        public bool IsDashboardPopUp {
            get { return __IsDashboardPopUp; }
            set { Set(() => IsDashboardPopUp, ref __IsDashboardPopUp, value); }
        }

        private bool __showCelebrity = true;

        public bool ShowCelebrity {
            get { return __showCelebrity; }
            set { Set(() => ShowCelebrity, ref __showCelebrity, value); }
        }

        private bool __showSpecialAcct = true;

        public bool ShowSpecialAcct {
            get { return __showSpecialAcct; }
            set { Set(() => ShowSpecialAcct, ref __showSpecialAcct, value); }
        }

        private bool __showHighlyValued;
        public bool ShowHighlyValued {
            get { return __showHighlyValued; }
            set { Set(() => ShowHighlyValued, ref __showHighlyValued, value); }
        }

        private string __highlyValuedRemark;
        public string HighlyValuedRemark {
            get { return __highlyValuedRemark; }
            set { Set(() => HighlyValuedRemark, ref __highlyValuedRemark, value); }
        }

        //IsBusy

        private bool __IsCompAllStatusBusy = false;

        public bool IsCompAllStatusBusy {
            get { return __IsCompAllStatusBusy; }
            set { Set(() => IsCompAllStatusBusy, ref __IsCompAllStatusBusy, value); }
        }

        private bool __IsAgentRemarkBusy;

        public bool IsAgentRemarkBusy {
            get { return __IsAgentRemarkBusy; }
            set { Set(() => IsAgentRemarkBusy, ref __IsAgentRemarkBusy, value); }
        }

        private bool __IsAgentDocBusy;
        private bool __IsAgentRelatedDocBusy;

        public bool IsAgentDocBusy {
            get { return __IsAgentDocBusy; }
            set { Set(() => IsAgentDocBusy, ref __IsAgentDocBusy, value); }
        }
        public bool IsAgentRelatedDocBusy {
            get { return __IsAgentRelatedDocBusy; }
            set { Set(() => IsAgentRelatedDocBusy, ref __IsAgentRelatedDocBusy, value); }
        }

        private bool __IsCustomerBusy;

        public bool IsCustomerBusy {
            get { return __IsCustomerBusy; }
            set { Set(() => IsCustomerBusy, ref __IsCustomerBusy, value); }
        }

        private bool __IsMemberCardBusy;

        public bool IsMemberCardBusy {
            get { return __IsMemberCardBusy; }
            set { Set(() => IsMemberCardBusy, ref __IsMemberCardBusy, value); }
        }

        private bool __IsSunPosExpBusy;

        public bool IsSunPosExpBusy {
            get { return __IsSunPosExpBusy; }
            set { Set(() => IsSunPosExpBusy, ref __IsSunPosExpBusy, value); }
        }

        private bool __IsRemittanceBusy;

        public bool IsRemittanceBusy {
            get { return __IsRemittanceBusy; }
            set { Set(() => IsRemittanceBusy, ref __IsRemittanceBusy, value); }
        }

        private bool __IsCustChipInfoBusy;

        public bool IsCustChipInfoBusy {
            get { return __IsCustChipInfoBusy; }
            set { Set(() => IsCustChipInfoBusy, ref __IsCustChipInfoBusy, value); }
        }

        private bool __IsRollingAmtBusy;

        public bool IsRollingAmtBusy {
            get { return __IsRollingAmtBusy; }
            set { Set(() => IsRollingAmtBusy, ref __IsRollingAmtBusy, value); }
        }

        private bool __IsLastestWinLossBusy;

        public bool IsLastestWinLossBusy {
            get { return __IsLastestWinLossBusy; }
            set { Set(() => IsLastestWinLossBusy, ref __IsLastestWinLossBusy, value); }
        }

        private bool __IsPokerLastestWinLossBusy;

        public bool IsPokerLastestWinLossBusy {
            get { return __IsPokerLastestWinLossBusy; }
            set { Set(() => IsPokerLastestWinLossBusy, ref __IsPokerLastestWinLossBusy, value); }
        }

        private bool __IsCreditControlBusy;

        public bool IsCreditControlBusy {
            get { return __IsCreditControlBusy; }
            set { Set(() => IsCreditControlBusy, ref __IsCreditControlBusy, value); }
        }

        private bool __IsCreditStatusBusy;

        public bool IsCreditStatusBusy {
            get { return __IsCreditStatusBusy; }
            set { Set(() => IsCreditStatusBusy, ref __IsCreditStatusBusy, value); }
        }

        private bool __IsCreditStatus_V2Busy;

        public bool IsCreditStatus_V2Busy {
            get { return __IsCreditStatus_V2Busy; }
            set { Set(() => IsCreditStatus_V2Busy, ref __IsCreditStatus_V2Busy, value); }
        }

        private bool __IsBusy_lvAgentSummaryCredit_UpLv;
        public bool IsBusy_lvAgentSummaryCredit_UpLv { get { return __IsBusy_lvAgentSummaryCredit_UpLv; } set { Set(() => IsBusy_lvAgentSummaryCredit_UpLv, ref __IsBusy_lvAgentSummaryCredit_UpLv, value); } }

        private bool __IsMDBossBusy;
        public bool IsMDBossBusy {
            get { return __IsMDBossBusy; }
            set { Set(() => IsMDBossBusy, ref __IsMDBossBusy, value); }
        }

        private string __FilterRemark;

        public string FilterRemark {
            get { return __FilterRemark; }
            set {
                Set(() => FilterRemark, ref __FilterRemark, value);
                RaisePropertyChanged("AgentRemarkHisForAgentSummayDataList");
            }
        }

        private bool __VisMDBossTelNo = false;

        public bool VisMDBossTelNo {
            get { return __VisMDBossTelNo; }
            set { Set(() => VisMDBossTelNo, ref __VisMDBossTelNo, value); }
        }

        private bool __VisMDBossIDNo = false;

        public bool VisMDBossIDNo {
            get { return __VisMDBossIDNo; }
            set { Set(() => VisMDBossIDNo, ref __VisMDBossIDNo, value); }
        }

        private bool __VisIDNo = false;

        public bool VisIDNo {
            get { return __VisIDNo; }
            set { Set(() => VisIDNo, ref __VisIDNo, value); }
        }

        private bool __VisTelNo = false;

        public bool VisTelNo {
            get { return __VisTelNo; }
            set { Set(() => VisTelNo, ref __VisTelNo, value); }
        }

        private bool __VisTelNoColumn = false;

        public bool VisTelNoColumn {
            get { return __VisTelNoColumn; }
            set { Set(() => VisTelNoColumn, ref __VisTelNoColumn, value); }
        }


        private bool __VisAddress = false;

        public bool VisAddress {
            get { return __VisAddress; }
            set { Set(() => VisAddress, ref __VisAddress, value); }
        }

        private string __FilterDocRemark;

        public string FilterDocRemark {
            get { return __FilterDocRemark; }
            set {
                Set(() => FilterDocRemark, ref __FilterDocRemark, value);
                RaisePropertyChanged("AgentDocList");
            }
        }

        private string __FilterRelatedDocRemark;

        public string FilterRelatedDocRemark {
            get { return __FilterRelatedDocRemark; }
            set {
                Set(() => FilterRelatedDocRemark, ref __FilterRelatedDocRemark, value);
                RaisePropertyChanged("AgentRelatedDocList");
            }
        }

        private string __FilterDocFileType;

        public string FilterDocFileType {
            get { return __FilterDocFileType; }
            set {
                Set(() => FilterDocFileType, ref __FilterDocFileType, value);
                RaisePropertyChanged("AgentDocList");
            }
        }

        private string __FilterRelatedDocFileType;

        public string FilterRelatedDocFileType {
            get { return __FilterRelatedDocFileType; }
            set {
                Set(() => FilterRelatedDocFileType, ref __FilterRelatedDocFileType, value);
                RaisePropertyChanged("AgentRelatedDocList");
            }
        }



        private string __FilterCustName;

        public string FilterCustName {
            get { return __FilterCustName; }
            set {
                Set(() => FilterCustName, ref __FilterCustName, value);
                RaisePropertyChanged("FilterCustomerDataList");
            }
        }

        private string __wNumOfPhoto;

        public string wNumOfPhoto {
            get {
                __wNumOfPhoto = (__curAgentPhotoIndex + 1) + " / 5";
                return __wNumOfPhoto;
            }
        }

        private int __wCreditRollRatio;

        public int wCreditRollRatio {
            get { return __wCreditRollRatio; }
            set {
                Set(() => wCreditRollRatio, ref __wCreditRollRatio, value);
            }
        }

        public ObservableCollection<GetCustomer_UserControlResult> CustomerDataList_All {
            get { return __customerDataList_All; }
            set {
                Set(() => CustomerDataList_All, ref __customerDataList_All, value);
            }
        }

        public ObservableCollection<GetCustomer_UserControlResult> CustomerDataList {
            get { return __customerDataList; }
            set {
                SelectedCustItemData = null;
                Set(() => CustomerDataList, ref __customerDataList, value);
                RaisePropertyChanged("FilterCustomerDataList");
            }
        }

        public ObservableCollection<GetCustomer_UserControlResult> FilterCustomerDataList {
            get {
                SelectedCustItemData = null;
                if (string.IsNullOrEmpty(FilterCustName)) {
                    return CustomerDataList;
                }
                //
                ObservableCollection<GetCustomer_UserControlResult> _list = new ObservableCollection<GetCustomer_UserControlResult>(CustomerDataList_All.Where(c => c.wCustCName.ToLower().Contains(FilterCustName.ToLower())));
                if (_list.Count() > 0) {
                    SelectedCustItemData = _list[0];
                }
                return _list;
            }
        }

        public ObservableCollection<GetAgentTypeRatioResult> AgentTypeRatioList {
            get { return __agentTypeRatioList; }
            set {
                Set(() => AgentTypeRatioList, ref __agentTypeRatioList, value);
            }
        }

        public GetCustomer_UserControlResult SelectedCustItemData {
            get { return __selectedCustItemData; }
            set {
                Set(() => SelectedCustItemData, ref __selectedCustItemData, value);
                if (__selectedCustItemData != null) {
                    UcCustPhotoVM.wRefRID = __selectedCustItemData.RowID;
                    UcCustPhotoVM.isVisReadOnly = System.Windows.Visibility.Visible;
                    UcCustPhotoVM.wTagDesc = __selectedCustItemData.wCustCName;
                    //2020-05-14，OP#38426,[黑名單]新增優化,"相關客人" 只擊該客人才彈出黑名單提示
                    var checklist = new BlackListCheckModel[] { new BlackListCheckModel { LogType = "CUST", CustFromDB = "RollsMary", CustomerRID = __selectedCustItemData.RowID, CustName = __selectedCustItemData.wCustCName, CustIDNo = __selectedCustItemData.wIDNo } };
                    LoadBlackListInfoByMatchKey(UcCompanyVM.wCompNo, checklist);

                } else {
                    UcCustPhotoVM.wRefRID = null;
                    UcCustPhotoVM.isVisReadOnly = System.Windows.Visibility.Hidden;
                    UcCustPhotoVM.wTagDesc = string.Empty;
                }
            }
        }

        private UcPhotoViewModel __ucCustPhotoVM;

        public UcPhotoViewModel UcCustPhotoVM {
            get {
                if (__ucCustPhotoVM == null) {
                    __ucCustPhotoVM = new UcPhotoViewModel("", FileCategory.CUSTOMER.ToString(), "mCustomer", null, FileType.ID.ToString(), false);
                    __ucCustPhotoVM.borderThickness = 0;
                    __ucCustPhotoVM.ucPhotoWidth = "290";
                    __ucCustPhotoVM.ucPhotoHeight = "215";
                    __ucCustPhotoVM.IsShowDefaultPhoto = true;
                    __ucCustPhotoVM.IsAutoSave = true;
                }
                return __ucCustPhotoVM;
            }
        }

        //戶口備註

        private ObservableCollection<Option> _remarkForFuncOptLst;

        public ObservableCollection<Option> RemarkForFuncOptLst {
            get {
                if (_remarkForFuncOptLst == null) {
                    _remarkForFuncOptLst = new ObservableCollection<Option>(Share.Global.OptionLst.RemarkForFuncOptLst.Options);
                }
                return _remarkForFuncOptLst;
            }
        }

        private ObservableCollection<Option> _remarkForLocationOptLst;

        public ObservableCollection<Option> RemarkForLocationOptLst {
            get {
                if (_remarkForLocationOptLst == null) {
                    _remarkForLocationOptLst = new ObservableCollection<Option>(Share.Global.OptionLst.DepartmentLst.Options);
                }
                return _remarkForLocationOptLst;
            }
        }

        //戶口文件
        public ObservableCollection<GetDocumentByRefRidResult> AgentDocList {
            get {
                ObservableCollection<GetDocumentByRefRidResult> _lst;
                if (FilterDocFileType == FileType.MD_AGENT_DOC.ToString()) {
                    _lst = new ObservableCollection<GetDocumentByRefRidResult>(__agentDocList.Where(e => e.wType.Contains("MD_")));
                } else {
                    _lst = new ObservableCollection<GetDocumentByRefRidResult>(__agentDocList.Where(e => (String.IsNullOrEmpty(FilterDocRemark) || e.wDesc.ToLower().Contains(FilterDocRemark.ToLower())) && (String.IsNullOrEmpty(FilterDocFileType)) || e.wType == FilterDocFileType));
                }
                return _lst;
            }
            private set {
                Set(() => AgentDocList, ref __agentDocList, value);
            }
        }

        //戶口關係文件
        private ObservableCollection<Option> _OrgRelatedFileTypeList;

        public ObservableCollection<Option> OrgRelatedFileTypeList {
            get {
                return _OrgRelatedFileTypeList;
            }
            set {
                Set(() => OrgRelatedFileTypeList, ref _OrgRelatedFileTypeList, value);
            }
        }

        private ObservableCollection<Option> _RelatedFileTypeList;

        public ObservableCollection<Option> RelatedFileTypeList {
            get {
                return _RelatedFileTypeList;
            }
            set {
                Set(() => RelatedFileTypeList, ref _RelatedFileTypeList, value);
            }
        }

        public ObservableCollection<GetAgentContractLstResult> AgentRelatedDocList {
            get {
                ObservableCollection<GetAgentContractLstResult> _lst;
                _lst = new ObservableCollection<GetAgentContractLstResult>(__agentRelatedDocList.Where(e => (String.IsNullOrEmpty(FilterRelatedDocRemark) || e.wDesc.ToLower().Contains(FilterRelatedDocRemark.ToLower())) && (e.wType == FilterRelatedDocFileType)));
                return _lst;
            }
            private set {
                Set(() => AgentRelatedDocList, ref __agentRelatedDocList, value);
            }
        }

        private static readonly string[] __DocExt = new string[] { "jpg", "jpeg", "png" };
        public GetDocumentByRefRidResult __SelectedAgentDoc;

        public GetDocumentByRefRidResult SelectedAgentDoc {
            get { return __SelectedAgentDoc; }
            set {
                Set(() => SelectedAgentDoc, ref __SelectedAgentDoc, value);
                SelectedDocImage = null;
                if (value != null && __DocExt.Contains((value.wDocExt ?? ""))) {
                    var _image = new BitmapImage();
                    try {

                        using (var _ms = new MemoryStream(value.wFileData.ToArray())) {
                            _image.BeginInit();
                            _image.CacheOption = BitmapCacheOption.OnLoad; // here
                            _image.StreamSource = _ms;
                            _image.EndInit();
                            SelectedDocImage = new ImageBrush();
                            SelectedDocImage.ImageSource = _image;
                            DocImageErrorMsg = "";
                        }
                    } catch (NotSupportedException) {
                        DocImageErrorMsg = Lang.global_msgNoPreview;
                    }
                } else {
                    DocImageErrorMsg = Lang.global_msgNoPreview;
                }
            }
        }

        public ImageBrush __SelectedDocImage;

        public ImageBrush SelectedDocImage {
            get { return __SelectedDocImage; }
            private set {
                Set(() => SelectedDocImage, ref __SelectedDocImage, value);
            }
        }

        public string __DocImageErrorMsg;

        public string DocImageErrorMsg {
            get { return __DocImageErrorMsg; }
            private set {
                Set(() => DocImageErrorMsg, ref __DocImageErrorMsg, value);
            }
        }

        public ObservableCollection<GetAgentRemarkHisForAgentSummayResult> AgentRemarkHisForAgentSummayDataList {
            get {
                if (string.IsNullOrEmpty(FilterRemark))
                    return __agentRemarkHisForAgentSummayDataList;
                else {
                    ObservableCollection<GetAgentRemarkHisForAgentSummayResult> _lst;
                    _lst = new ObservableCollection<GetAgentRemarkHisForAgentSummayResult>(__agentRemarkHisForAgentSummayDataList.Where(e => e.wRemark.ToLower().Contains(FilterRemark.ToLower())));
                    return _lst;
                }
            }
            private set {
                Set(() => AgentRemarkHisForAgentSummayDataList, ref __agentRemarkHisForAgentSummayDataList, value);
            }
        }

        //<!--最近輸贏數 LastestWinLoss-->
        public ObservableCollection<GetCustWinLossTranListResult> CustWinLossTranDataList {
            get { return __custWinLossTranDataList; }
            private set {
                Set(() => CustWinLossTranDataList, ref __custWinLossTranDataList, value);
            }
        }

        //<!--Poker最近輸贏數 PokerLastestWinLoss-->
        public ObservableCollection<GetPokerCustWinLossTranListResult> PokerCustWinLossTranDataList {
            get { return __PokerCustWinLossTranDataList; }
            private set {
                Set(() => PokerCustWinLossTranDataList, ref __PokerCustWinLossTranDataList, value);
            }
        }

        private UcPagerViewModel _LastWinLoss_UcPagerVM;

        public UcPagerViewModel LastWinLoss_UcPagerVM {
            get {
                if (_LastWinLoss_UcPagerVM == null) {
                    _LastWinLoss_UcPagerVM = new UcPagerViewModel();
                    _LastWinLoss_UcPagerVM.PropertyChanged += _LastWinLoss_UcPagerVM_PropertyChanged;
                }
                return _LastWinLoss_UcPagerVM;
            }
        }



        private UcPagerViewModel _PokerLastWinLoss_UcPagerVM;

        public UcPagerViewModel PokerLastWinLoss_UcPagerVM {
            get {
                if (_PokerLastWinLoss_UcPagerVM == null) {
                    _PokerLastWinLoss_UcPagerVM = new UcPagerViewModel();
                    _PokerLastWinLoss_UcPagerVM.PropertyChanged += _PokerLastWinLoss_UcPagerVM_PropertyChanged;
                }
                return _PokerLastWinLoss_UcPagerVM;
            }
        }

        //<!--會員卡 MemberCard-->
        public ObservableCollection<GetAgentCardInfoResult> AgentCardInfoDataList {
            get { return __agentCardInfoDataList; }
            private set {
                Set(() => AgentCardInfoDataList, ref __agentCardInfoDataList, value);
            }
        }

        public ObservableCollection<GetSunPosExpTranListResult> SunPosExpTranList {
            get { return __sunPosExpTranList; }
            private set {
                Set(() => SunPosExpTranList, ref __sunPosExpTranList, value);
            }
        }

        public ObservableCollection<GetRemittanceTranListResult> RemittanceTranList {
            get { return __remittanceTranList; }
            private set {
                Set(() => RemittanceTranList, ref __remittanceTranList, value);
            }
        }

        public ObservableCollection<GetRemittanceLabelResult> RemittanceLabelList {
            get { return __remittanceLabelList; }
            private set {
                Set(() => RemittanceLabelList, ref __remittanceLabelList, value);
            }
        }

        private UcPagerViewModel _AgentCard_UcPagerVM;

        public UcPagerViewModel AgentCard_UcPagerVM {
            get {
                if (_AgentCard_UcPagerVM == null) {
                    _AgentCard_UcPagerVM = new UcPagerViewModel();
                    _AgentCard_UcPagerVM.PropertyChanged += _AgentCard_UcPagerVM_PropertyChanged;
                }
                return _AgentCard_UcPagerVM;
            }
        }

        private UcPagerViewModel _SunPosExp_UcPagerVM;

        public UcPagerViewModel SunPosExp_UcPagerVM {
            get {
                if (_SunPosExp_UcPagerVM == null) {
                    _SunPosExp_UcPagerVM = new UcPagerViewModel();
                    _SunPosExp_UcPagerVM.PropertyChanged += _SunPosExp_UcPagerVM_PropertyChanged;
                }
                return _SunPosExp_UcPagerVM;
            }
        }

        private UcPagerViewModel _Remittance_UcPagerVM;

        public UcPagerViewModel Remittance_UcPagerVM {
            get {
                if (_Remittance_UcPagerVM == null) {
                    _Remittance_UcPagerVM = new UcPagerViewModel();
                    _Remittance_UcPagerVM.PropertyChanged += _Remittance_UcPagerVM_PropertyChanged;
                }
                return _Remittance_UcPagerVM;
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcDateViewModel _UcMCardDateVM;

        public RollsMary.Base.ViewModel.UserControls.UcDateViewModel UcMCardDateVM {
            get {
                if (_UcMCardDateVM == null) {
                    _UcMCardDateVM = new UcDateViewModel();
                    _UcMCardDateVM.IsShowDate = false;
                    _UcMCardDateVM.IsShowYear = false;
                    _UcMCardDateVM.IsShowYearMth = true;
                    if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
                        var array = LoginInfo.wPeriodCodeIn.Split('_');
                        if (array.Length > 1) {
                            _UcMCardDateVM.wYearMth = array[1];
                        }
                    } else {
                        _UcMCardDateVM.wYearMth = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE_YEARMTH);
                    }
                }
                return _UcMCardDateVM;
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcDateViewModel _UcSunPosExpDateVM;

        public RollsMary.Base.ViewModel.UserControls.UcDateViewModel UcSunPosExpDateVM {
            get {
                if (_UcSunPosExpDateVM == null) {
                    _UcSunPosExpDateVM = new UcDateViewModel();
                    _UcSunPosExpDateVM.IsShowDate = false;
                    _UcSunPosExpDateVM.IsShowYear = false;
                    _UcSunPosExpDateVM.IsShowYearMth = true;
                    if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
                        var array = LoginInfo.wPeriodCodeIn.Split('_');
                        if (array.Length > 1) {
                            _UcSunPosExpDateVM.wYearMth = array[1];
                        }
                    } else {
                        _UcSunPosExpDateVM.wYearMth = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE_YEARMTH);
                    }
                }
                return _UcSunPosExpDateVM;
            }
        }

        //<!--轉碼概況-->
        public ObservableCollection<GetAgentSummary_RollingAmtResult> AgentSummary_RollingAmtDataList {
            get { return __agentSummary_RollingAmtDataList; }
            private set {
                Set(() => AgentSummary_RollingAmtDataList, ref __agentSummary_RollingAmtDataList, value);
            }
        }

        //<!--信貸監控 CreditControl-->
        public ObservableCollection<GetAgentSummary_AllIOUTraceResult> AgentSummary_ALLIOUTraceDataList {
            get { return __agentSummary_ALLIOUTraceDataList; }
            private set {
                Set(() => AgentSummary_ALLIOUTraceDataList, ref __agentSummary_ALLIOUTraceDataList, value);
            }
        }

        private UcPagerViewModel _ALLIOUTrace_UcPagerVM;

        public UcPagerViewModel ALLIOUTrace_UcPagerVM {
            get {
                if (_ALLIOUTrace_UcPagerVM == null) {
                    _ALLIOUTrace_UcPagerVM = new UcPagerViewModel();
                    _ALLIOUTrace_UcPagerVM.PropertyChanged += _ALLIOUTrace_UcPagerVM_PropertyChanged;
                }
                return _ALLIOUTrace_UcPagerVM;
            }
        }

        private string __CreditControlStatusItem = "ALL";

        public string CreditControlStatusItem {
            get { return __CreditControlStatusItem; }
            set {
                Set(() => CreditControlStatusItem, ref __CreditControlStatusItem, value);

                SelectedIOUTraceIncl_IOU =
                SelectedIOUTraceIncl_CashIOU =
                SelectedIOUTraceIncl_Operate =
                SelectedIOUTraceIncl_Foreign = false;

                switch (value) {
                    case "ALL":
                        SelectedIOUTraceIncl_IOU =
                        SelectedIOUTraceIncl_CashIOU =
                        SelectedIOUTraceIncl_Operate =
                        SelectedIOUTraceIncl_Foreign = true;
                        break;

                    case "IOU":
                        SelectedIOUTraceIncl_IOU =
                        SelectedIOUTraceIncl_CashIOU = true;
                        break;

                    case "Y":
                        SelectedIOUTraceIncl_IOU =
                        SelectedIOUTraceIncl_CashIOU =
                        SelectedIOUTraceIncl_Operate = true;
                        break;

                    case "F":
                        SelectedIOUTraceIncl_IOU =
                        SelectedIOUTraceIncl_CashIOU =
                        SelectedIOUTraceIncl_Foreign = true;
                        break;
                }
                //Load_AgentSummary_ALLIOUTrace();
                _ALLIOUTrace_UcPagerVM.PageNum = 1;
            }
        }

        private string __creditControlPeriodType = "";
        public string CreditControlPeriodType { get { return __creditControlPeriodType; } set { __creditControlPeriodType = value; /*Load_AgentSummary_ALLIOUTrace();*/ _ALLIOUTrace_UcPagerVM.PageNum = 1; } }

        //<!--SCM客人概況-->
        public ObservableCollection<GetCustomerChipTranInfoResult> CustomerChipTranInfo { get { return __customerChipTranInfo; } set { Set(() => CustomerChipTranInfo, ref __customerChipTranInfo, value); } }


        //<!--信貸額概況 CreditStatus-->
        public ObservableCollection<GetAgentSummaryCredit_UpLvlResult> AgentSummaryCredit_Summary { get { return __agentSummaryCredit_Summary; } set { Set(() => AgentSummaryCredit_Summary, ref __agentSummaryCredit_Summary, value); } }

        public ObservableCollection<GetAgentSummaryCredit_UpLvlResult> AgentSummaryCredit_Summary_UpLv { get { return __agentSummaryCredit_Summary_UpLv; } set { Set(() => AgentSummaryCredit_Summary_UpLv, ref __agentSummaryCredit_Summary_UpLv, value); } }

        public ObservableCollection<AgentSummaryCreditInfoModel> AgentSummaryCreditInfoDataList {
            get { return __agentSummaryCreditInfoDataList; }
            private set {
                Set(() => AgentSummaryCreditInfoDataList, ref __agentSummaryCreditInfoDataList, value);
                Raise_CreditInfo();
            }
        }

        public List<GetAgentSummaryCredit_UpLvl_DtlResult> AgentSummaryCredit_UpLvl_Dtl_Filter { get { return __agentSummaryCredit_UpLvl_Dtl_Filter; } set { Set(() => AgentSummaryCredit_UpLvl_Dtl_Filter, ref __agentSummaryCredit_UpLvl_Dtl_Filter, value); } }



        public ObservableCollection<Base.BaseService.GetAgentSummaryCredit_UpLvl_V3Result> AgentSummaryCredit_Summary_UpLv_V3 {
            get { return __agentSummaryCredit_Summary_UpLv_V3; }
            set { Set(() => AgentSummaryCredit_Summary_UpLv_V3, ref __agentSummaryCredit_Summary_UpLv_V3, value); }
        }

        //<!--信貸額概況 CreditStatus--> For Popup
        public ObservableCollection<GetAgentSummaryCredit_UpLvlResult> PopCredit_Summary { get { return __PopCredit_Summary; } set { Set(() => PopCredit_Summary, ref __PopCredit_Summary, value); } }

        public ObservableCollection<GetAgentSummaryCredit_UpLvl_DtlResult> PopCredit_Summary_Dtl { get { return __PopCredit_Summary_Dtl; } set { Set(() => PopCredit_Summary_Dtl, ref __PopCredit_Summary_Dtl, value); } }
        public ObservableCollection<GetAgentSummaryCredit_UpLvl_AgentLevelResult> PopCredit_Summary_AgLv { get { return __PopCredit_Summary_AgLv; } set { Set(() => PopCredit_Summary_AgLv, ref __PopCredit_Summary_AgLv, value); } }

        public ObservableCollection<GetAgentSummaryCredit_UpLvlResult> PopCredit_Summary_UpLv { get { return __PopCredit_Summary_UpLv; } set { Set(() => PopCredit_Summary_UpLv, ref __PopCredit_Summary_UpLv, value); } }
        public ObservableCollection<GetAgentSummaryCredit_UpLvl_DtlResult> PopCredit_Summary_UpLv_Dtl { get { return __PopCredit_Summary_UpLv_Dtl; } set { Set(() => PopCredit_Summary_UpLv_Dtl, ref __PopCredit_Summary_UpLv_Dtl, value); } }
        public ObservableCollection<GetAgentSummaryCredit_UpLvl_AgentLevelResult> PopCredit_Summary_UpLv_AgLv { get { return __PopCredit_Summary_UpLv_AgLv; } set { Set(() => PopCredit_Summary_UpLv_AgLv, ref __PopCredit_Summary_UpLv_AgLv, value); } }

        public ObservableCollection<GetMonthlyInterestResult> PopMonthlyInterest { get { return __PopMonthlyInterest; } set { Set(() => PopMonthlyInterest, ref __PopMonthlyInterest, value); } }

        /*
         * 股本       --SO
         * 月息       --M
         * 娛樂場額   --CASINOCREDITAMT
         * 信貸額     --CREDITAMT
         * U可簽額    --CREDITAMTU
         * 個人借貸   --CASHTYPECH
         * 凍結       --FREEZE
         * 消費信用額 --EXPCREDITAMT
         *
         * 海外       --FOREIGN
         * 營運       --OPERATE
         */
        public AgentSummaryCreditInfoModel CI_SO { get { if (AgentSummaryCreditInfoDataList != null) { return AgentSummaryCreditInfoDataList.Where(q => q.wTypeCode == "SO").FirstOrDefault(); } else { return null; } } }
        public AgentSummaryCreditInfoModel CI_M { get { if (AgentSummaryCreditInfoDataList != null) { return AgentSummaryCreditInfoDataList.Where(q => q.wTypeCode == "M").FirstOrDefault(); } else { return null; } } }
        public AgentSummaryCreditInfoModel CI_CASINOCREDITAMT { get { if (AgentSummaryCreditInfoDataList != null) { return AgentSummaryCreditInfoDataList.Where(q => q.wTypeCode == "CASINOCREDITAMT").FirstOrDefault(); } else { return null; } } }
        public AgentSummaryCreditInfoModel CI_CREDITAMT { get { if (AgentSummaryCreditInfoDataList != null) { return AgentSummaryCreditInfoDataList.Where(q => q.wTypeCode == "CREDITAMT").FirstOrDefault(); } else { return null; } } }
        public AgentSummaryCreditInfoModel CI_CREDITAMTU { get { if (AgentSummaryCreditInfoDataList != null) { return AgentSummaryCreditInfoDataList.Where(q => q.wTypeCode == "CREDITAMTU").FirstOrDefault(); } else { return null; } } }
        public AgentSummaryCreditInfoModel CI_CREDITAMTPOKER { get { if (AgentSummaryCreditInfoDataList != null) { return AgentSummaryCreditInfoDataList.Where(q => q.wTypeCode == "CI_CREDITAMTPOKER").FirstOrDefault(); } else { return null; } } }
        public AgentSummaryCreditInfoModel CI_CASHTYPECH { get { if (AgentSummaryCreditInfoDataList != null) { return AgentSummaryCreditInfoDataList.Where(q => q.wTypeCode == "CASHTYPECH").FirstOrDefault(); } else { return null; } } }
        public AgentSummaryCreditInfoModel CI_FREEZE { get { if (AgentSummaryCreditInfoDataList != null) { return AgentSummaryCreditInfoDataList.Where(q => q.wTypeCode == "FREEZE").FirstOrDefault(); } else { return null; } } }
        public AgentSummaryCreditInfoModel CI_EXPCREDITAMT { get { if (AgentSummaryCreditInfoDataList != null) { return AgentSummaryCreditInfoDataList.Where(q => q.wTypeCode == "EXPCREDITAMT").FirstOrDefault(); } else { return null; } } }
        public AgentSummaryCreditInfoModel CI_FOREIGN { get { if (AgentSummaryCreditInfoDataList != null) { return AgentSummaryCreditInfoDataList.Where(q => q.wTypeCode == "FOREIGN").FirstOrDefault(); } else { return null; } } }
        public AgentSummaryCreditInfoModel CI_OPERATE { get { if (AgentSummaryCreditInfoDataList != null) { return AgentSummaryCreditInfoDataList.Where(q => q.wTypeCode == "OPERATE").FirstOrDefault(); } else { return null; } } }

        private string __CreditStatusItem = "ALL";

        public string CreditStatusItem {
            get { return __CreditStatusItem; }
            set {
                Set(() => CreditStatusItem, ref __CreditStatusItem, value);
                AgentSummaryCredit_Summary = null;
                AgentSummaryCreditInfoDataList = null;
                AgentSummaryCredit_UpLvl_Dtl_Filter = null;

                PopCredit_Summary_Dtl = null;
                PopCredit_Summary_AgLv = null;
                PopMonthlyInterest = null;

                Load_AgentSummary_CreditInfo();
            }
        }

        //private string __CreditStatusItemV2 = "ALL";

        //public string CreditStatusItemV2 {
        //    get { return __CreditStatusItemV2; }
        //    set {
        //        Set(() => CreditStatusItemV2, ref __CreditStatusItemV2, value);
        //        Load_AgentSummary_CreditInfo_V2();
        //    }
        //}

        private string __CreditStatusItemV3 = "ALL";

        public string CreditStatusItemV3 {
            get { return __CreditStatusItemV3; }
            set {
                Set(() => CreditStatusItemV3, ref __CreditStatusItemV3, value);
                Load_AgentSummary_CreditInfo_V3();
            }
        }


        private bool __btnCreditStatusUpLvSummary = false;

        public bool btnCreditStatusUpLvSummary {
            get { return __btnCreditStatusUpLvSummary; }
            set {
                Set(() => btnCreditStatusUpLvSummary, ref __btnCreditStatusUpLvSummary, value);
                if (value) {
                    Load_CreditSummary_UpLv();
                } else {
                    AgentSummaryCredit_Summary_UpLv = null;
                    PopCredit_Summary_UpLv_Dtl = null;
                    PopCredit_Summary_UpLv_AgLv = null;
                }
            }
        }

        private string __custWinLossPeriodType = "";
        public string CustWinLossPeriodType { get { return __custWinLossPeriodType; } set { __custWinLossPeriodType = value; /*Load_CustWinLossTran();*/ _LastWinLoss_UcPagerVM.PageNum = 1; } }

        private string __custWinLossChipType = "";
        public string CustWinLossChipType { get { return __custWinLossChipType; } set { __custWinLossChipType = value; /*Load_CustWinLossTran();*/ _LastWinLoss_UcPagerVM.PageNum = 1; } }

        private string __custWinLossPlayType = "";
        public string CustWinLossPlayType { get { return __custWinLossPlayType; } set { __custWinLossPlayType = value; /*Load_CustWinLossTran();*/ _LastWinLoss_UcPagerVM.PageNum = 1; } }

        private string __custWinLossLocation = "";
        public string CustWinLossLocation { get { return __custWinLossLocation; } set { __custWinLossLocation = value; /*Load_CustWinLossTran();*/ _LastWinLoss_UcPagerVM.PageNum = 1; } }

        private int __custWinLossCompany = 0;
        public int CustWinLossCompany { get { return __custWinLossCompany; } set { __custWinLossCompany = value; /*Load_CustWinLossTran();*/ LastWinLoss_UcPagerVM.PageNum = 1; } }

        private string __custWinLossCurrency = "";
        public string CustWinLossCurrency { get { return __custWinLossCurrency; } set { __custWinLossCurrency = value; /*Load_CustWinLossTran();*/ _LastWinLoss_UcPagerVM.PageNum = 1; } }

        private string __PokercustWinLossPeriodType = "";
        public string PokerCustWinLossPeriodType { get { return __PokercustWinLossPeriodType; } set { __PokercustWinLossPeriodType = value; /*Load_CustWinLossTran();*/ _PokerLastWinLoss_UcPagerVM.PageNum = 1; } }

        private string __PokerCustWinLossChipType = "";
        public string PokerCustWinLossChipType { get { return __PokerCustWinLossChipType; } set { __PokerCustWinLossChipType = value; /*Load_CustWinLossTran();*/ _PokerLastWinLoss_UcPagerVM.PageNum = 1; } }

        private string __PokercustWinLossPlayType = "";
        public string PokerCustWinLossPlayType { get { return __PokercustWinLossPlayType; } set { __PokercustWinLossPlayType = value; /*Load_CustWinLossTran();*/ _PokerLastWinLoss_UcPagerVM.PageNum = 1; } }

        private string __wTotalWinLoss;
        public string wTotalWinLoss { get { return __wTotalWinLoss; } set { Set(() => wTotalWinLoss, ref __wTotalWinLoss, value); } }

        private string __wPokerTotalWinLoss;
        public string wPokerTotalWinLoss { get { return __wPokerTotalWinLoss; } set { Set(() => wPokerTotalWinLoss, ref __wPokerTotalWinLoss, value); } }

        // 保密玩
        private char __wIsHiddenPlay_WL = 'N';
        public char wIsHiddenPlay_WL { get { return __wIsHiddenPlay_WL; } set { Set(() => wIsHiddenPlay_WL, ref __wIsHiddenPlay_WL, value); /*Load_CustWinLossTran();*/ } }
        private char __wIsHiddenPlay_Rb = 'N';
        public char wIsHiddenPlay_Rb { get { return __wIsHiddenPlay_Rb; } set { Set(() => wIsHiddenPlay_Rb, ref __wIsHiddenPlay_Rb, value); /*Load_AgentRollingAmt();*/ } }
        private char __wIsHiddenPlay_CA = 'N';
        public char wIsHiddenPlay_CA { get { return __wIsHiddenPlay_CA; } set { Set(() => wIsHiddenPlay_CA, ref __wIsHiddenPlay_CA, value); } }


        private int __creditAmtFirstWidth = 100;
        public int CreditAmtFirstWidth { get { return __creditAmtFirstWidth; } set { Set(() => CreditAmtFirstWidth, ref __creditAmtFirstWidth, value); } }

        //AgentSummary_CompAll 集團概況
        public ObservableCollection<GetAgentSummary_AmountByCurrCodeResult> AgentSummaryCompAll_Summary { get { return __agentSummaryCompAll_Summary; } set { Set(() => AgentSummaryCompAll_Summary, ref __agentSummaryCompAll_Summary, value); } }

        public ObservableCollection<GetAgentSummary_AmountByCurrCodeResult> AgentSummaryCompAll_Penalty { get { return __agentSummaryCompAll_Penalty; } set { Set(() => AgentSummaryCompAll_Penalty, ref __agentSummaryCompAll_Penalty, value); } }
        //AgentSummary_CompAll 集團概況  For Popup

        public ObservableCollection<GetChipTranResult> PopCompAll_Summary_ChipTran { get { return __PopCompAll_Summary_ChipTran; } set { Set(() => PopCompAll_Summary_ChipTran, ref __PopCompAll_Summary_ChipTran, value); } }
        private ObservableCollection<GetExpTranByAgentCageResult> PopCompAll_Summary_ExpTran { get { return __PopCompAll_Summary_ExpTran; } set { Set(() => PopCompAll_Summary_ExpTran, ref __PopCompAll_Summary_ExpTran, value); } }
        public ObservableCollection<GetCapitalTran_StoreResult> PopCompAll_Summary_CapitalTran { get { return __PopCompAll_Summary_CapitalTran; } set { Set(() => PopCompAll_Summary_CapitalTran, ref __PopCompAll_Summary_CapitalTran, value); } }
        public ObservableCollection<GetAgentSummary_IOUStatusDtl2Result> PopCompAll_Summary_IOUStatusDtl { get { return __PopCompAll_Summary_IOUStatusDtl; } set { Set(() => PopCompAll_Summary_IOUStatusDtl, ref __PopCompAll_Summary_IOUStatusDtl, value); } }

        //public ObservableCollection<GetRollChkSum_ByCurrCodeResult> PopCompAll_Summary_RollChkSum { get { return __PopCompAll_Summary_RollChkSum; } set { Set(() => PopCompAll_Summary_RollChkSum, ref __PopCompAll_Summary_RollChkSum, value); } }
        public ObservableCollection<GetIOUPenalty_Grp_AgentResult> PopCompAll_Summary_IOUPenalty { get { return __PopCompAll_Summary_IOUPenalty; } set { Set(() => PopCompAll_Summary_IOUPenalty, ref __PopCompAll_Summary_IOUPenalty, value); } }

        //DLAgentExpCredit For Popup
        private DataList<GetDLAgentExpCreditResult> _DLAgentExpCreditLst;

        public DataList<GetDLAgentExpCreditResult> DLAgentExpCreditLst { get { return _DLAgentExpCreditLst; } set { Set(() => DLAgentExpCreditLst, ref _DLAgentExpCreditLst, value); } }

        private ObservableCollection<mLookupModel> _agentTypeList;

        public ObservableCollection<mLookupModel> AgentTypeList {
            get { return _agentTypeList; }
            set {
                Set(() => AgentTypeList, ref _agentTypeList, value);
            }
        }

        private int __headerHeight = 40;

        public int HeaderHeight {
            get { return __headerHeight; }
            set { __headerHeight = value; }
        }

        private int __wAgentCountRatio = 0;

        public int wAgentCountRatio {
            get { return __wAgentCountRatio; }
            set {
                Set(() => wAgentCountRatio, ref __wAgentCountRatio, value);
            }
        }

        private int __wGamblersCountRatio = 0;

        public int wGamblersCountRatio {
            get { return __wGamblersCountRatio; }
            set {
                Set(() => wGamblersCountRatio, ref __wGamblersCountRatio, value);
            }
        }

        private int __wAgentCapitalRatio = 0;

        public int wAgentCapitalRatio {
            get { return __wAgentCapitalRatio; }
            set {
                Set(() => wAgentCapitalRatio, ref __wAgentCapitalRatio, value);
            }
        }

        private int __wGamblersCapitalRatio = 0;

        public int wGamblersCapitalRatio {
            get { return __wGamblersCapitalRatio; }
            set {
                Set(() => wGamblersCapitalRatio, ref __wGamblersCapitalRatio, value);
            }
        }

        private string __curCreditControlV2_AgentCodeIn = string.Empty;

        public string curCreditControlV2_AgentCodeIn {
            get { return __curCreditControlV2_AgentCodeIn; }
            set {
                Set(() => curCreditControlV2_AgentCodeIn, ref __curCreditControlV2_AgentCodeIn, value);
            }
        }

        private List<AgentFollowListItem> __AgentFollowVMList = new List<AgentFollowListItem>();
        public List<AgentFollowListItem> AgentFollowVMList {
            get { return __AgentFollowVMList; }
            set {
                Set(() => AgentFollowVMList, ref __AgentFollowVMList, value);
            }
        }

        private List<GetAgentFollowResult> __AgentFollowList = new List<GetAgentFollowResult>();
        public List<GetAgentFollowResult> AgentFollowList {
            get { return __AgentFollowList; }
            set {
                Set(() => AgentFollowList, ref __AgentFollowList, value);
            }
        }

        private List<GetAgentFollowDtl_ByAgentCodeInResult> __AgentFollowDtlList = new List<GetAgentFollowDtl_ByAgentCodeInResult>();
        public List<GetAgentFollowDtl_ByAgentCodeInResult> AgentFollowDtlList {
            get { return __AgentFollowDtlList; }
            set {
                Set(() => AgentFollowDtlList, ref __AgentFollowDtlList, value);
            }
        }

        //private bool __IsActivated = false;
        //public bool IsActivated { get { return __IsActivated; } set { Set(() => IsActivated, ref __IsActivated, value); } }

        private CheckAgentIVRResultModel __CheckAgentIVRResult = new CheckAgentIVRResultModel();
        public CheckAgentIVRResultModel CheckAgentIVRResult { get { return __CheckAgentIVRResult; } set { Set(() => CheckAgentIVRResult, ref __CheckAgentIVRResult, value); } }

        private SolidColorBrush __CheckAgentMobileStatusBackgroundColor = new SolidColorBrush(Colors.Red);

        public SolidColorBrush CheckAgentMobileStatusBackgroundColor {
            get { return __CheckAgentMobileStatusBackgroundColor; }
            set { Set(() => CheckAgentMobileStatusBackgroundColor, ref __CheckAgentMobileStatusBackgroundColor, value); }
        }

        private string __CheckAgentMobileStatusContent = Lang.wNotActivated;
        public string CheckAgentMobileStatusContent { get { return __CheckAgentMobileStatusContent; } set { Set(() => CheckAgentMobileStatusContent, ref __CheckAgentMobileStatusContent, value); } }

        #endregion getters and setters


        #region public functions

        public override void Preload() {
            bool _isCorrectParam = false;
            if (ParamIn != null) {
                if (ParamIn.bRt is GetAgentSummaryRt) {
                    GetAgentSummaryRt = ParamIn.bRt as GetAgentSummaryRt;
                    _isCorrectParam = true;
                } else if (!string.IsNullOrEmpty(ParamIn.bAgentCodeIn)) {
                    string _agentCodeIn = ParamIn.bAgentCodeIn;
                    if (GetAgentSummaryRt == null) {
                        GetAgentSummaryRt = new GetAgentSummaryRt();
                    }
                    GetAgentSummaryRt.pAgentCodeIn = _agentCodeIn;




                    _isCorrectParam = true;
                }
            }

            if (_isCorrectParam) {
                __PageAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;
                Run_Base_Command(CommandLst.SearchCommand);

                //SetUserEnquiryLog(UserEnquiryType.AGENT, "VIEW");
                //Load_AgentSummary();
                //Load_AgentRemark();
            }
            base.Preload();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);

            if (pFunctionCd == ViewModelCode.AGENTDTL.ToString() && pRtnType == PopupResultType.Success) {
                Load_AgentSummary(base.UpdateUserRid);
                Load_CreditControlLabel();
                Load_Files();
            } else if (pFunctionCd == ViewModelCode.AGENTDTL.ToString() && pRtnType == PopupResultType.Cancel) {
                Load_Files();
            } else if (pFunctionCd == ViewModelCode.POPUPUPLOADFILE.ToString() && pRtnType == PopupResultType.Success) {
                Load_Files();
            } else if (pFunctionCd == ViewModelCode.SETTLEINSTANT && pRtnType == PopupResultType.Success && IsShowPointsStatusDtl) {
                LoadPointsStatus();
            } else if (pFunctionCd == ViewModelCode.AGENTEXT && pRtnType == PopupResultType.Success) {
                Load_AgentSummary(base.UpdateUserRid);
                Load_CreditControlLabel();
            } else if (pFunctionCd == ViewModelCode.AGENTIDENTITYLST.ToString()) {
                Load_AgentIdentity();
            } else if (pFunctionCd == ViewModelCode.CREDITDTL) {
                if (IsShowCreditStatus_V2Dtl) {
                    Load_AgentSummary_CreditInfo_V3();
                }
            }
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "GetAgentRemarkHisForAgentSummayResult":
        //            base.Base_ListViewExport<GetAgentRemarkHisForAgentSummayResult>(pListView);
        //            break;

        //        case "GetAgentSummary_AmountByCurrCodeResult":
        //            base.Base_ListViewExport<GetAgentSummary_AmountByCurrCodeResult>(pListView);
        //            break;

        //        case "GetAgentSummaryCredit_UpLvlResult":
        //            base.Base_ListViewExport<GetAgentSummaryCredit_UpLvlResult>(pListView);
        //            break;

        //        case "GetAgentSummary_AllIOUTraceResult":
        //            base.Base_ListViewExport<GetAgentSummary_AllIOUTraceResult>(pListView);
        //            break;

        //        case "GetCustWinLossTranListResult":
        //            base.Base_ListViewExport<GetCustWinLossTranListResult>(pListView);
        //            break;

        //        case "GetAgentCardInfoResult":
        //            base.Base_ListViewExport<GetAgentCardInfoResult>(pListView);
        //            break;

        //        case "GetAgentSummary_RollingAmtResult":
        //            base.Base_ListViewExport<GetAgentSummary_RollingAmtResult>(pListView);
        //            break;

        //        case "GetAgentSummary_AgentAuthResult":
        //            base.Base_ListViewExport<GetAgentSummary_AgentAuthResult>(pListView);
        //            break;
        //    }
        //}

        public override void Run_SaveCommand() {
            bool _ucApplicationSaveSuccess = true;
            if (UcAgentApplicationVM.NewPhoto)
                _ucApplicationSaveSuccess = UcAgentApplicationVM.SaveFile(UcAgentApplicationVM.wRefRID.ToString(), base.UpdateUserRid ?? (BaseUpdateUserRID ?? 0));

            bool _ucAgentIDSaveSuccess = true;
            if (UcAgentIDVM.NewPhoto)
                _ucAgentIDSaveSuccess = UcAgentIDVM.SaveFile(UcAgentIDVM.wRefRID.ToString(), base.UpdateUserRid ?? (BaseUpdateUserRID ?? 0));

            bool _ucAgentPassportSaveSuccess = true;
            if (UcAgentPassportVM.NewPhoto)
                _ucAgentPassportSaveSuccess = UcAgentPassportVM.SaveFile(UcAgentPassportVM.wRefRID.ToString(), base.UpdateUserRid ?? (BaseUpdateUserRID ?? 0));

            bool _ucAgentPhotoSaveSuccess = true;
            if (UcAgentPhotoVM.NewPhoto)
                _ucAgentPhotoSaveSuccess = UcAgentPhotoVM.SaveFile(UcAgentPhotoVM.wRefRID.ToString(), base.UpdateUserRid ?? (BaseUpdateUserRID ?? 0));

            bool _ucAgentSignatureSaveSuccess = true;
            if (UcAgentSignatureVM.NewPhoto)
                _ucAgentSignatureSaveSuccess = UcAgentSignatureVM.SaveFile(UcAgentSignatureVM.wRefRID.ToString(), base.UpdateUserRid ?? (BaseUpdateUserRID ?? 0));

            if (_ucApplicationSaveSuccess && _ucAgentIDSaveSuccess && _ucAgentPassportSaveSuccess && _ucAgentPhotoSaveSuccess && _ucAgentSignatureSaveSuccess) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            }
            base.Run_SaveCommand();
        }

        public void SavePhoto(long pUpdateUserRid) {
            bool _ucApplicationSaveSuccess = true;
            if (UcAgentApplicationVM.NewPhoto)
                _ucApplicationSaveSuccess = UcAgentApplicationVM.SaveFile(UcAgentApplicationVM.wRefRID.ToString(), pUpdateUserRid);

            bool _ucAgentIDSaveSuccess = true;
            if (UcAgentIDVM.NewPhoto)
                _ucAgentIDSaveSuccess = UcAgentIDVM.SaveFile(UcAgentIDVM.wRefRID.ToString(), pUpdateUserRid);

            bool _ucAgentPassportSaveSuccess = true;
            if (UcAgentPassportVM.NewPhoto)
                _ucAgentPassportSaveSuccess = UcAgentPassportVM.SaveFile(UcAgentPassportVM.wRefRID.ToString(), pUpdateUserRid);

            bool _ucAgentPhotoSaveSuccess = true;
            if (UcAgentPhotoVM.NewPhoto)
                _ucAgentPhotoSaveSuccess = UcAgentPhotoVM.SaveFile(UcAgentPhotoVM.wRefRID.ToString(), pUpdateUserRid);

            bool _ucAgentSignatureSaveSuccess = true;
            if (UcAgentSignatureVM.NewPhoto)
                _ucAgentSignatureSaveSuccess = UcAgentSignatureVM.SaveFile(UcAgentSignatureVM.wRefRID.ToString(), pUpdateUserRid);

            if (_ucApplicationSaveSuccess && _ucAgentIDSaveSuccess && _ucAgentPassportSaveSuccess && _ucAgentPhotoSaveSuccess && _ucAgentSignatureSaveSuccess) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            }
            base.Run_SaveCommand();
        }

        public override void Run_SearchCommand() {
            ShowLst = null;
            Load_AgentSummary(base.UpdateUserRid);
            Load_CreditControlLabel();
            Load_AgentRemark();
            ReloadShowLst();
        }

        #endregion public functions

        #region private functions

        private async void LoadBlackListInfoByMatchKey(int pCompNo, BlackListCheckModel[] pChecklist, bool pIsCheckCust = true) {
            string _hitBlackListTitle = pIsCheckCust ? Lang.txtCusHitBalckLst : Lang.txtAuthHitBlackLst;
            var _rp = await __repository.GetBlackListInfoByMatchKeyV2Async(new GetBlackListInfoByMatchKeyV2Rt { pCompNo = pCompNo, pCheckLst = pChecklist });
            //var _rp = await __repository.GetBlackListInfoByMatchKeyV2Async(new GetBlackListInfoByMatchKeyV2Rt { pCompNo = pCompNo, pCheckLst = new BlackListCheckModel[] { new BlackListCheckModel { LogType = "AGENT_SUMMARY", AgentCodeIn = pAgentCodeIn, CustFromDB = "", CustomerRID = null, CustIDNo = "", CustName = "", CustBirthDate = null } } });
            if (_rp.msg == "OK") {
                List<BlackListItem> _BlackListItem = new List<BlackListItem>();
                if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                    string _blackCName = Lang.txtAgentBlackCName;
                    foreach (var item in _rp.wLst) {
                        string _blackBirthDate = "";
                        if (item.BirthDate != null) {
                            _blackBirthDate = ((DateTime)item.BirthDate).ToString(ConstantString.STR_DATE);
                        }
                        //string _blackListLogCondition = "";
                        //_blackListLogCondition = string.IsNullOrWhiteSpace(item.LogCondition) ? "" : RollsMary.Share.Global.OptionLst.LogConditionOptLst.Options.Where(w => w.Key == item.LogCondition).FirstOrDefault()?.Title;
                        string _blackListType = "";
                        _blackListType = string.IsNullOrWhiteSpace(item.BlackListType) ? "" : RollsMary.Share.Global.OptionLst.LogBlackListTypeOptLst.Options.Where(w => w.Key == item.BlackListType).FirstOrDefault()?.Title;
                        byte[] pbyte = null;
                        if (item.PhotoData != null) {
                            pbyte = item.PhotoData.ToArray();
                        }
                        _BlackListItem.Add(new BlackListItem() {
                            BlackListName = item.BlackListName,
                            BlackListType = _blackListType,
                            BlackListCompName = item.BlackListCompName,
                            IDNo = item.IDNo,
                            IDTypeName = item.IDTypeName,
                            BirthDate = item.BirthDate,
                            IsMatchBirthDate = item.IsMatchBirthDate,
                            IsMatchIDNo = item.IsMatchIDNo,
                            IsMatchName = item.IsMatchName,
                            //Remark = item.Remark + (!string.IsNullOrWhiteSpace(item.CheckName) ? string.Format(" " + _hitBlackListTitle, item.CheckName, _blackListType) : ""),
                            Remark = item.Remark,                                                                                                               //OP#40521, [黑名單] 黑名單優化 2021-02-03
                            RemarkTitle = (!string.IsNullOrWhiteSpace(item.CheckName) ? string.Format(_hitBlackListTitle, item.CheckName, _blackListType) : ""), //OP#40521, [黑名單] 黑名單優化 2021-02-03
                            IsDisplayRemarkTitle = !string.IsNullOrWhiteSpace(item.CheckName),                                                                    //OP#40521, [黑名單] 黑名單優化 2021-02-03
                            //Photo = _image,
                            PhotoByte = pbyte,
                            PhotoGuid = item.PhotoUUID
                        }); ;
                    }

                    Messenger.Default.Send(new BlackLstMessage {
                        Title = Lang.txtBalckLst,
                        BlackList = _BlackListItem
                    });
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }


        private async void LoadAgentSummaryProfileNotify(string agentCodeIn) {
            //OP#30229 2019-06-25 根據個人化設定，顯示提示
            IsReturnIOUNotify = false;
            IsChipBNotify = false;
            IsBeforeMarkerNotify = false;
            if (string.IsNullOrWhiteSpace(agentCodeIn)) {
                return;
            }
            var _rp = await __repository.GetAgentSummaryProfileNotifyByAgentCodeIn(new GetAgentSummaryProfileNotifyByAgentCodeInRt { pAgentCodeIn = agentCodeIn });
            if (_rp.msg == "OK") {
                if (_rp.wLst.Count() > 0) {
                    IsReturnIOUNotify = (_rp.wLst[0].IsReturnIOUNotify == "Y");
                    IsChipBNotify = (_rp.wLst[0].IsChipBNotify == "Y");
                    IsBeforeMarkerNotify = (_rp.wLst[0].IsBeforeMarkerNotify == "Y");
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

        }

        private async void Load_AgentRemark() {
            try {
                IsAgentRemarkBusy = true;
                this.GetAgentByAgentCodeRt.pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn;
                this.GetAgentByAgentCodeRt.pAgentCode = this.GetAgentSummaryRt.pAgentCode;
                // Fix Bug:Task #21424 查數易沒有顯示不活躍戶口的備註 (OP#3399)，去掉GetAgentByAgentCode，
                // 不活躍的這個去掉GetAgentByAgentCode sp Get不出來，也可以不用Get
                // GetAgentByAgentCodeRp _agentRp = await __repository.GetAgentByAgentCode(GetAgentByAgentCodeRt);
                // If(_agentRp != null && _agentRp.wData != null) {
                GetAgentRemarkHistoryRp _agentRemarkHistoryRp = await __repository.GetAgentRemarkHistoryListAsync(new GetAgentRemarkHistoryRt() {
                    pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,//_agentRp.wData.wAgentCodeIn,
                    pCompNo = Share.Global.LoginInfo.wCompNo,
                    pUserRid = Share.Global.LoginInfo.wUserRid ?? 0,
                    pForFunc = string.Join(",", RemarkForFuncOptLst.Where(q => q.IsSelected == true).Select(s => s.Key.ToString()).ToArray()),
                    pLocation = string.Join(",", RemarkForLocationOptLst.Where(q => q.IsSelected == true).Select(s => s.Key.ToString()).ToArray())
                });
                AgentRemarkHisForAgentSummayDataList = (_agentRemarkHistoryRp.mLst != null && _agentRemarkHistoryRp.mLst.Count() > 0) ? new ObservableCollection<GetAgentRemarkHisForAgentSummayResult>(_agentRemarkHistoryRp.mLst.OrderByDescending(o => o.wImportance)) : null;
                // }
            } finally {
                IsAgentRemarkBusy = false;
            }
        }

        private async void Load_CreditControlLabel() {
            IsNoPlan = Is60Return =
           IsCreditTypeStopM = IsCreditOver = IsHoldComm = IsSmallAmount = IsCompliance = Visibility.Collapsed;

            GetCreditControlLabelDisplay_ByAgentCodeInRt _rt = new GetCreditControlLabelDisplay_ByAgentCodeInRt { pAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn };
            GetCreditControlLabelDisplay_ByAgentCodeInRp _u = await __repository.GetCreditControlLabelDisplay_ByAgentCodeInAsync(_rt);
            if (_u.msg == "OK") {
                if (_u.wLst.Count() > 0) {
                    ObservableCollection<GetCreditControlLabelDisplay_ByAgentCodeInResult> _LabelDisplay = new ObservableCollection<GetCreditControlLabelDisplay_ByAgentCodeInResult>(_u.wLst);
                    if (_LabelDisplay.Where(q => q.wLabel == "HOLDCOMM").Count() > 0)
                        IsHoldComm = Visibility.Visible;
                    if (_LabelDisplay.Where(q => q.wLabel == "MTHINTRELATE").Count() > 0)
                        IsMthIntreLate = Visibility.Visible;
                    if (_LabelDisplay.Where(q => q.wLabel == "NoResponse").Count() > 0)
                        IsNoPlan = Visibility.Visible;
                    if (_LabelDisplay.Where(q => q.wLabel == "StopM").Count() > 0)
                        IsCreditTypeStopM = Visibility.Visible;
                    if (_LabelDisplay.Where(q => q.wLabel == "60Return").Count() > 0)
                        Is60Return = Visibility.Visible;
                    if (_LabelDisplay.Where(q => q.wLabel == "SmallAmount").Count() > 0)
                        IsSmallAmount = Visibility.Visible;
                    if (_LabelDisplay.Where(q => q.wLabel == "IsCreditExpire").Count() > 0)
                        IsCreditExpire = Visibility.Visible;
                    if (_LabelDisplay.Where(q => q.wLabel == "SOLUTION").Count() > 0)
                        IsCompliance = Visibility.Visible;

                    if (_LabelDisplay.Where(q => q.wLabel == "MarkerHoldComm").Count() > 0)
                        IsMarkerHoldComm = true;

                    //if (Convert.ToDouble(CreditControlSummaryCredit_Summary.Where(q => q.wAgentCodeIn == GetAgentSummaryRt.pAgentCodeIn).FirstOrDefault().wTtlCreditAmt) / Convert.ToDouble(CreditControlSummaryCredit_Summary.Where(q => q.wAgentCodeIn == GetAgentSummaryRt.pAgentCodeIn).FirstOrDefault().wTtlOutstanding) > 0.9)
                    //    IsCreditOver = Visibility.Visible;

                    if (_LabelDisplay.Where(q => q.wLabel == "Attention" || q.wLabel == "DISCONNECT" || q.wLabel == "BLACKLIST" || q.wLabel == "REALLOCATE").Count() > 0)
                        MessageBox.Show(Lang.msgWarnCreditControl);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }

        public async void Load_AgentSummary(long? pUpdateUserRid) {
            try {
                this.IsBusy = true;

                #region agent search SMS
                long _updateUserRid = pUpdateUserRid ?? 0;
                if (_updateUserRid != 0) {
                    AgentSearchRequest _jsonRequest = new AgentSearchRequest();
                    _jsonRequest.pSMSType = "AGENTSUMMARY_SEARCH";
                    _jsonRequest.pAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;
                    _jsonRequest.pUpdBy = _updateUserRid;
                    _jsonRequest.pUpdDT = DateTime.UtcNow.AddHours(8);
                    //_jsonRequest.pDailyCashInAmt = __dailyCashInAmt + ((FinancialServiceType != "WITHDRAWAL")? UcAmount_DepositTypeVM.wAmountHKD_Ttl)
                    Share.Models.SMS.SetSunERPSMSModel sunERPSMSModel = new Share.Models.SMS.SetSunERPSMSModel();
                    sunERPSMSModel.RowID = 0;
                    sunERPSMSModel.CompNo = LoginInfo.wCompNo;
                    sunERPSMSModel.SMSType = "AGENTSUMMARY_SEARCH";
                    sunERPSMSModel.ReferRID = Int64.Parse(GetAgentSummaryRt.pAgentCodeIn);
                    sunERPSMSModel.UUID = "";
                    sunERPSMSModel.JsonRequest = JsonConvert.SerializeObject(_jsonRequest);
                    sunERPSMSModel.JsonContent = "";
                    sunERPSMSModel.RecStatus = "O";
                    sunERPSMSModel.CrtDT = DateTime.UtcNow.AddHours(8);
                    sunERPSMSModel.CrtBy = _updateUserRid;
                    sunERPSMSModel.UpdDT = DateTime.UtcNow.AddHours(8);
                    sunERPSMSModel.UpdBy = _updateUserRid;
                    sunERPSMSModel.Response = "";
                    sunERPSMSModel.Priority = 5;
                    sunERPSMSModel.ActionDT = DateTime.UtcNow.AddHours(8);

                    //StoreRepository _repository = new StoreRepository();
                    SendBaseSunERPSMSResultAsync(sunERPSMSModel);
                }
                #endregion
                //Get agent general info
                GetAgentSummaryRt.bUsrId = pUpdateUserRid.ToString();
                var _Task_agentSummaryRp = __repository.GetAgentSummary(GetAgentSummaryRt);
                var _Task_agentAuthRp = __repository.GetAgentAuthByCodeIn(new GetAgentAuthByCodeInRt() {
                    pAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn,
                    pType = ""
                });


                if (GetAgentSummaryRt.pAgentCodeIn != LoginInfo.wIOUCallingList_AgentCodeIn)
                    LoginInfo.wIOUCallingList_RowID = 0;

                LoginInfo.wIsMDAgent = "N";
                LoginInfo.wIOUCallingList_AgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;


                await Task.WhenAll(_Task_agentSummaryRp, _Task_agentAuthRp);

                GetAgentSummaryRp _agentSummaryRp = await _Task_agentSummaryRp;
                GetAgentAuthByCodeInRp _agentAuthRp = await _Task_agentAuthRp;

                if (_agentSummaryRp.msg == "OK") {
                    GetAgentSummaryResult _rtn = _agentSummaryRp.wData;

                    //Async Load before Await.....
                    Load_AgentTypeRatio(GetAgentSummaryRt.pAgentCodeIn);
                    //Load_AgentSummary_FollowGrp(GetAgentSummaryRt.pAgentCodeIn);
                    LoadAgentFollow(GetAgentSummaryRt.pAgentCodeIn);
                    //LoadAgentFollowDtl(GetAgentSummaryRt.pAgentCodeIn);
                    //SetAgentFollowVM();
                    UcAgentLabelVM.wAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;
                    UcAgentLabelMDViewModel.wAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;
                    UcAgentCreditLabelVM.wAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;

                    UcAgentLabel_MDRecoverVM.wType = "AGENTSUMMARY_MD";
                    UcAgentLabel_MDRecoverVM.wAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;

                    Load_AgentRemark();
                    PopUpAgentRemark(GetAgentSummaryRt.pAgentCodeIn);

                    Load_AgentIdentity();
                    LoadIVRStatus(GetAgentSummaryRt.pAgentCodeIn);
                    //------------------------------------------------------------------------

                    if (_rtn != null) {
                        GetAgentSummaryRt.pAgentCodeIn = _rtn.wAgentCodeIn;
                        GetAgentSummaryRt.pAgentCode = _rtn.wAgentCode;
                        AgentSummaryData = _rtn;
                        AgentSummaryData.wAccountType = BaseIsTelB ? "Normal" : AgentSummaryData.wAccountType;

                        UcAgentPhotoVM.wRefRID = _rtn.RowID;
                        UcAgentIDVM.wRefRID = _rtn.RowID;
                        UcAgentPassportVM.wRefRID = _rtn.RowID;
                        UcAgentApplicationVM.wRefRID = _rtn.RowID;
                        UcAgentSignatureVM.wRefRID = _rtn.RowID;
                        UcPhotoVM = UcAgentIDVM;
                        UcCreditDescVM.TypeKey = _rtn.wType;

                        AgentCode = GetAgentSummaryRt.pAgentCode;
                        AgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;
                        ShowMDBoss = _rtn.wIsShowMDBoss == "Y" ? true : false;
                        LoginInfo.wIsMDAgent = _rtn.wIsMDAgent;

                        Load_AgentMDBoss(_rtn.wAgentCodeIn);

                        Load_LookUp();
                        Load_AgentTypeRatioV2(_rtn.wAgentCodeIn);


                        AgentAuthByCodeInDataList = new ObservableCollection<GetAgentSummary_AgentAuthResult>(_agentAuthRp.wLst.Where(q => q.wAuthIdentity != "ASSISTANT" && q.wAuthIdentity != "MARKETNG" && q.wAuthIdentity != "DIRECTOR" && q.wAuthIdentity != "MDBOSS")
                        .OrderBy(q => q.wAuthIdentity == "BOSS" ? 1 : q.wAuthIdentity == "OWNER" ? 2 : 3).ThenBy(q => !String.IsNullOrEmpty(q.wRoomAuTypeCode) ? 1 : q.wAuOther == 'Y' ? 2 : 3).ThenBy(q => q.wAuthIdentity));
                        //.OrderByDescending(q => q.wAuthIdentity == "AUTH").ThenBy(q => q.wAuthIdentity));

                        //turn AuCode To Lang
                        foreach (var auth in AgentAuthByCodeInDataList) {
                            //auth.wRoomAuthDataList = new ObservableCollection<string>();
                            if (!string.IsNullOrWhiteSpace(auth.wRoomAuTypeCode)) {
                                string _cageAuthDataStr = string.Empty;
                                string[] cageAuthList = auth.wRoomAuTypeCode.Split(',');
                                foreach (var auCode in cageAuthList) {
                                    //auth.wRoomAuthDataList.Add(GetAuthLang(auCode));
                                    _cageAuthDataStr = _cageAuthDataStr + ((Array.IndexOf(cageAuthList, auCode) + 1 == 0) ? "‧ " : " ‧ ") + GetAuthLang(auCode);
                                }
                                if (auth.wAuOther == 'Y') {
                                    _cageAuthDataStr = _cageAuthDataStr + " ‧ " + Lang.wAuOther + "(" + auth.wAuOtherRemark + ")";
                                }
                                auth.wCageAuthDataStr = _cageAuthDataStr;//2018-07-04 
                            } else {
                                if (auth.wAuOther == 'Y') {
                                    auth.wCageAuthDataStr = "‧ " + Lang.wAuOther + "(" + auth.wAuOtherRemark + ")";
                                }
                            }

                            //auth.wExpAuthDataList = new ObservableCollection<string>();
                            if (!string.IsNullOrWhiteSpace(auth.wExpAuTypeCode)) {
                                string _expAuthDataStr = string.Empty;
                                string[] expAuthList = auth.wExpAuTypeCode.Split(',');
                                foreach (var auCode in expAuthList) {
                                    //auth.wExpAuthDataList.Add(GetAuthLang(auCode));
                                    _expAuthDataStr = _expAuthDataStr + (((Array.IndexOf(expAuthList, auCode) + 1) % 5 == 1) ? "‧ " : " ‧ ") + GetAuthLang(auCode);
                                    if ((Array.IndexOf(expAuthList, auCode) + 1) / 5 > 0 && (Array.IndexOf(expAuthList, auCode) + 1) % 5 == 0) {
                                        _expAuthDataStr = _expAuthDataStr + Environment.NewLine;
                                    }
                                }
                                if (auth.wAuRemark == 'Y') {
                                    _expAuthDataStr = _expAuthDataStr + " ‧ " + Lang.txtRemarkTitle + "(" + auth.wAuRemarkValue + ")";
                                }
                                auth.wExpAuthDataStr = _expAuthDataStr;
                            } else {
                                if (auth.wAuRemark == 'Y') {
                                    auth.wExpAuthDataStr = "‧ " + Lang.txtRemarkTitle + "(" + auth.wAuRemarkValue + ")";
                                }
                            }
                        }

                        //Update IVR User
                        List<GetAgentSummary_AgentAuthResult> _agentCodeInList = AgentAuthByCodeInDataList.ToList();
                        _agentCodeInList.Add(new GetAgentSummary_AgentAuthResult() {
                            wAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                            wAgentCode_Display = AgentSummaryData.wAgentCode_Display,
                            wCName = AgentSummaryData.wCName
                        });

                        if (_agentCodeInList.Count() > 0) {

                            UpdateCiscoInOut(_agentCodeInList);

                        }

                        if (LoginInfo.wIsCounter) {
                            Func.SendMoniterMessage(new Share.Models.DualMonDataModel() {
                                wAgentCode = AgentSummaryData.wAgentCode,
                                wAgentCName = AgentSummaryData.wCName,
                                wType = "AGENT",
                                wAmount = null,
                                wTotalAmount = null,
                                wCurDateTime = DateTime.UtcNow.AddHours(8)
                            });

                            PostIPad3Bo(IPAD3BOType.Post_Profile, new Ipad3Bo_PostAgentProfileActionModel() {
                                pdevice = LoginInfo.wDevice,
                                ptoken = "",
                                wAccountType = AgentSummaryData.wAccountType,
                                wAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                                wAgentCode = AgentSummaryData.wAgentCode,
                                wCName = AgentSummaryData.wCName,
                                pGender = AgentSummaryData.wSex.ToString(),
                                wLanguage = AgentSummaryData.wLang1,
                                pAgentType_AP = "A"

                            });
                        }

                        bool __isSHR_InterfaceOn = false;

                        if (AgentSummaryData.wType == "AGENT") {
                            VisVIPPersonButton = Visibility.Visible;
                            VisCreateLIMO = VisNewExp = VisNewMarker = VisEditAgent = VisEditCredit = VisNewUnderAgent = VisNewAuthorize = VisWithdrawChipBook = VisLatestSalary = VisRollingCentre = VisEditAgentSMSType = Visibility.Visible;

                            VisAuthentication = Visibility.Visible;

                            VisUnlockAgentAccLockButton = Check_RoleFunction("SEARCH", UNLOCK_ACCOUNT) ? Visibility.Visible : Visibility.Collapsed;//OP#41838
                            VisUnlockAgentIVRLockButton = Check_RoleFunction("SEARCH", UNLOCK_IVR) ? Visibility.Visible : Visibility.Collapsed;//OP#41838

                            //wDisplay = "N";

                            if ((AgentSummaryData.wShareLevel ?? 1).Equals(1) && !AgentSummaryData.wIsShareGrp.Equals("Y")) {
                                VisNew2ndShareHolderGroup = Visibility.Visible;
                            } else {
                                VisNew2ndShareHolderGroup = Visibility.Collapsed;
                            }
                            // Is SHR Interface On
                            //bool __isSHR_InterfaceOn = false;
                            __isSHR_InterfaceOn = (SysInfo.GetLoginInfoCtrlParam("SHR_MODE") == "Y" && AgentSummaryData.wAgentLevel == 1) ? true : false;
                            if (__isSHR_InterfaceOn == true) {
                                VisCreateLIMO = VisNewExp = VisNewMarker = VisEditCredit = VisNewAuthorize = VisWithdrawChipBook = VisLatestSalary = VisStoreCTransferTo =
                                VisSettleTranInstant = VisNew2ndShareHolderGroup = VisRollingCentre = Visibility.Collapsed;
                                VisEditCredit = VisNewUnderAgent = Visibility.Visible;
                            } else {
                                VisSettleTranInstant = SysInfo.GetLoginInfoSysParam("IS_ENABLE_INSTANT_V2", "") == "Y" ? Visibility.Visible : Visibility.Collapsed; ;
                                VisSettleTranInstant_V3 = SysInfo.GetLoginInfoSysParam("IS_ENABLE_INSTANT_V3", "") == "Y" ? Visibility.Visible : Visibility.Collapsed;
                            }
                        } else if (AgentSummaryData.wType == "STORE") {
                            VisVIPPersonButton = Visibility.Visible;
                            VisEditAgent = VisWithdrawChipBook = Visibility.Visible;
                            VisEditCredit = VisNewAuthorize = VisNewUnderAgent = VisStoreCTransferTo = VisLatestSalary = Visibility.Collapsed;
                        } else if (AgentSummaryData.wType == "STOREC") {
                            VisVIPPersonButton = Visibility.Visible;
                            VisStoreCTransferTo = VisWithdrawChipBook = Visibility.Visible;
                            VisCreateLIMO = VisNewExp = VisNewMarker = VisEditAgent = VisEditCredit = VisNewAuthorize = VisNewUnderAgent = VisLatestSalary = Visibility.Collapsed;
                        }


                        Load_RelateAgentData(_rtn.wAgentCodeIn);
                        Load_RelateAgent_OtherData(_rtn.wAgentCodeIn);
                        Load_AgentData(_rtn.wAgentCodeIn);



                        VisChipTranDiscountChipExchange = LoginInfo.wCompLocationGrp == "philip02" ? Visibility.Visible : Visibility.Collapsed;


                        VisAgentAuth = VisChipTranConvert = Visibility.Visible;
                        VisGroupMarkerInfo = AgentSummaryData.wIsExtGrp == 'Y' && !base.IsPopup ? Visibility.Visible : Visibility.Collapsed;

                        VisChipTranCurrExchange = SysInfo.mSysTable.Where(w => w.wItemCode == "RATE_CARD").Select(m => m.wValue).FirstOrDefault() == AgentCodeIn ? Visibility.Visible : Visibility.Collapsed;

                        if (AgentSummaryData.wType != "AGENT") {
                            //IsShowPointsStatus = IsShowCreditStatus = IsShowCreditControl = IsShowLastestWinLoss = IsShowMemberCard = false;
                            IsShowCreditStatus = IsShowCreditStatus_V2 = IsShowCreditControl = IsShowLastestWinLoss = IsShowMemberCard = IsShowSunPosExp = IsShowRemittance = false;
                            VisAgentAuth = Visibility.Collapsed;
                        }

                        if (LoginInfo.wLineGrp != "") {
                            //用戶各廳概況舊版沒有，先不用處理
                        }

                        if (__isSHR_InterfaceOn == true) {
                            VisAgentAuth = Visibility.Collapsed;
                            IsShowMemberCard = false;
                            IsShowSunPosExp = false;
                            IsShowLastestWinLoss = false;
                        }

                        if (VisCreateLIMO == Visibility.Collapsed && VisAuthentication == Visibility.Collapsed && VisEditAgent == Visibility.Collapsed && VisNewUnderAgent == Visibility.Collapsed &&
                            VisNewAuthorize == Visibility.Collapsed && VisWithdrawChipBook == Visibility.Collapsed && VisNewMarker == Visibility.Collapsed) {
                            VisShowAdvButton = Visibility.Collapsed;
                            ShowAgentSummaryAuthButton_ADV = true;
                        }

                        VisRollingCentre = BaseIsTelB ? Visibility.Collapsed : VisRollingCentre;
                        VisCreateLIMO = BaseIsTelB ? Visibility.Collapsed : VisCreateLIMO;
                        VisEditMDAgentCommand = BaseIsTelB ? Visibility.Collapsed : VisEditMDAgentCommand;

                    }
                } else {
                    ShowCRMTopBar = ShowCRMRightBar = ShowCRMTopBarV2 = ShowCRMRightBarV2 = false;
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _agentSummaryRp.msg);
                }

                ////OP#24155, 加載個人化設定 20190106
                //LoadAgentProfileAppsSetting(GetAgentSummaryRt.pAgentCodeIn);

                //OP#30229 2019-06-25 根據個人化設定，顯示提示
                LoadAgentSummaryProfileNotify(GetAgentSummaryRt.pAgentCodeIn);

                //2020-04-14，OP#37040,查數易內相關客人HIT中黑名單時需要彈出提示 
                // LoadBlackListInfoByMatchKey(LoginInfo.wCompNo, GetAgentSummaryRt.pAgentCodeIn);


                // 2020-07-22 16:30 OP#39426 黑名單增加提示條件  AG_SUMMARY_AUTH  查數易 戶口/授權 
                var _blackListCheckAuth = new BlackListCheckModel[] { new BlackListCheckModel { LogType = "AG_SUMMARY_AUTH", CustFromDB = "RollsMary", AgentCodeIn = GetAgentSummaryRt.pAgentCodeIn } };
                LoadBlackListInfoByMatchKey(UcCompanyVM.wCompNo, _blackListCheckAuth, false);



                //2020-12-10 OP#41856 - 查數易監控訊息
                if (_updateUserRid != 0) {
                    GetUsr_ByRowIDForAgentRp rp = __repository.GetUsr_ByRowId(_updateUserRid);
                    if (rp.wLst.wDept == "CAGE") {
                        AgentMonitorRequest _jsonRequest = new AgentMonitorRequest();
                        _jsonRequest.pSMSType = "AGENT_SUMMARY_MONITOR";
                        _jsonRequest.pAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;
                        _jsonRequest.pUpdBy = _updateUserRid;
                        _jsonRequest.pUpdDT = DateTime.UtcNow.AddHours(8);
                        _jsonRequest.pCompNo = LoginInfo.wCompNo;
                        _jsonRequest.pMachineName = LoginInfo.wMachineName;

                        Share.Models.SMS.SetSunERPSMSModel sunERPSMSModel = new Share.Models.SMS.SetSunERPSMSModel();
                        sunERPSMSModel.RowID = 0;
                        sunERPSMSModel.CompNo = LoginInfo.wCompNo;
                        sunERPSMSModel.SMSType = "AGENT_SUMMARY_MONITOR";
                        sunERPSMSModel.ReferRID = Int64.Parse(GetAgentSummaryRt.pAgentCodeIn);
                        sunERPSMSModel.UUID = "";
                        sunERPSMSModel.JsonRequest = JsonConvert.SerializeObject(_jsonRequest);
                        sunERPSMSModel.JsonContent = "";
                        sunERPSMSModel.RecStatus = "O";
                        sunERPSMSModel.CrtDT = DateTime.UtcNow.AddHours(8);
                        sunERPSMSModel.CrtBy = _updateUserRid;
                        sunERPSMSModel.UpdDT = DateTime.UtcNow.AddHours(8);
                        sunERPSMSModel.UpdBy = _updateUserRid;
                        sunERPSMSModel.Response = "";
                        sunERPSMSModel.Priority = 5;
                        sunERPSMSModel.ActionDT = DateTime.UtcNow.AddHours(8).AddMinutes(10);


                        SendBaseSunERPSMSResultAsync(sunERPSMSModel);
                    }
                }


            } finally {
                this.IsBusy = false;
            }
        }

        private string GetAuthLang(string code) {
            switch (code) {
                case "AU_COMM":
                    return RollsMary.Share.Resources.Lang.wAuComm;
                case "AU_STORE":
                    return RollsMary.Share.Resources.Lang.wAuStore;
                case "AU_IOU":
                    return RollsMary.Share.Resources.Lang.wAuIOU;
                case "AU_FREE_CAR":
                    return RollsMary.Share.Resources.Lang.txtAu_Free_Car;
                case "AU_CHARGED_CAR":
                    return RollsMary.Share.Resources.Lang.txtAu_Charged_Car;
                case "AU_PLACE_EXPENSE_CATE_F":
                    return RollsMary.Share.Resources.Lang.txtAu_Place_Expense_Cate_F;
                case "AU_SIGNTHE_BILL":
                    return RollsMary.Share.Resources.Lang.txtAu_Signthe_Bill;
                case "AU_ROOM":
                    return RollsMary.Share.Resources.Lang.txtRoomNo;
                case "AU_BOAT":
                    return RollsMary.Share.Resources.Lang.txtAu_Boat;
                case "AU_TICKET":
                    return RollsMary.Share.Resources.Lang.AirTic;
                case "AU_FLIGHT":
                    return RollsMary.Share.Resources.Lang.wHelicopter;
                case "AU_SHOW_TICKET":
                    return RollsMary.Share.Resources.Lang.ShowTic;
                case "AU_CHECKIN_BOOKING":
                    return RollsMary.Share.Resources.Lang.typeCHECK_IN_SERVICE_Core;
                case "AU_PRIVATE_PLANE_BOOKING":
                    return RollsMary.Share.Resources.Lang.typePRIVATEPLANETICKET_Core;
                case "AU_VISA":
                    return RollsMary.Share.Resources.Lang.wIDType_VISA;
                case "AU_SHOPPING":
                    return RollsMary.Share.Resources.Lang.wAuShopping;
                case "AU_YACHT":
                    return RollsMary.Share.Resources.Lang.txtAu_Yacht;
                case "AU_SUN_TRIP":
                    return RollsMary.Share.Resources.Lang.txtAu_Sun_Trip;
                case "AU_WALLET":
                    return RollsMary.Share.Resources.Lang.txtAu_Wallet;
                case "AU_CHECK_POINT":
                    return RollsMary.Share.Resources.Lang.txtAu_Check_Point;
                default:
                    return code;
            }
        }

        private async void UpdateCiscoInOut(List<GetAgentSummary_AgentAuthResult> pagentCodeInList) {

            foreach (GetAgentSummary_AgentAuthResult _auth in pagentCodeInList) {
                string _currAgentCodeIn = _auth.wAgentCodeIn;
                string _currAgentCode_Display = _auth.wAgentCode_Display;
                string _currAgentName = _auth.wCName;

                if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid)) {
                    //user selection has higher priority
                    if (pagentCodeInList.Where(w => w.wAgentCodeIn == SysInfo.CiscoOut.AgentCodeIn).Any()) {
                        _currAgentCodeIn = pagentCodeInList.Where(w => w.wAgentCodeIn == SysInfo.CiscoOut.AgentCodeIn).Select(s => s.wAgentCodeIn).FirstOrDefault() ?? "";
                        _currAgentCode_Display = pagentCodeInList.Where(w => w.wAgentCodeIn == SysInfo.CiscoOut.AgentCodeIn).Select(s => s.wAgentCode_Display).FirstOrDefault() ?? "";
                        _currAgentName = pagentCodeInList.Where(w => w.wAgentCodeIn == SysInfo.CiscoOut.AgentCodeIn).Select(s => s.wCName).FirstOrDefault() ?? "";
                    }

                    if (SysInfo.CiscoOut.TelAgentList.Where(w => w.AgentCodeIn == _currAgentCodeIn).Any()) {
                        //if (SysInfo.CiscoOut.AgentCodeIn != _currAgentCodeIn) {
                        SetActionUpdateTelRequestAgentRp _requestAgentRtn = await __repository.SetActionUpdateTelRequestAgent(new SetActionUpdateTelRequestAgentRt() {
                            bMainCompNo = Share.Global.LoginInfo.wCompMainNo,
                            pAgentCodeIn = _currAgentCodeIn,
                            pGuid = SysInfo.CiscoOut.Guid
                        });

                        if (_requestAgentRtn.msg == "OK") {
                            SysInfo.CiscoOut.AgentCodeIn = _currAgentCodeIn;
                            SysInfo.CiscoOut.AgentCode = _currAgentCode_Display;
                            SysInfo.CiscoOut.AgentName = _currAgentName;
                        } else {
                            ShowMessage(DialogType.Caution, Lang.global_msgError + ":" + _requestAgentRtn.msg);
                            return;
                        }
                        //}

                        break;
                    }

                } else if (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid)) {
                    //user selection has higher priority
                    if (pagentCodeInList.Where(w => w.wAgentCodeIn == SysInfo.CiscoIn.AgentCodeIn).Any()) {
                        _currAgentCodeIn = pagentCodeInList.Where(w => w.wAgentCodeIn == SysInfo.CiscoIn.AgentCodeIn).Select(s => s.wAgentCodeIn).FirstOrDefault() ?? "";
                        _currAgentCode_Display = pagentCodeInList.Where(w => w.wAgentCodeIn == SysInfo.CiscoIn.AgentCodeIn).Select(s => s.wAgentCode_Display).FirstOrDefault() ?? "";
                        _currAgentName = pagentCodeInList.Where(w => w.wAgentCodeIn == SysInfo.CiscoIn.AgentCodeIn).Select(s => s.wCName).FirstOrDefault() ?? "";
                    }

                    if (SysInfo.CiscoIn.TelAgentList.Where(w => w.AgentCodeIn == _currAgentCodeIn).Any()) {
                        //if (SysInfo.CiscoIn.AgentCodeIn != _currAgentCodeIn) {
                        SetActionUpdateTelRequestAgentRp _requestAgentRtn = await __repository.SetActionUpdateTelRequestAgent(new SetActionUpdateTelRequestAgentRt() {
                            bMainCompNo = Share.Global.LoginInfo.wCompMainNo,
                            pAgentCodeIn = _currAgentCodeIn,
                            pGuid = SysInfo.CiscoIn.Guid
                        });

                        if (_requestAgentRtn.msg == "OK") {
                            SysInfo.CiscoIn.AgentCodeIn = _currAgentCodeIn;
                            SysInfo.CiscoIn.AgentCode = _currAgentCode_Display;
                            SysInfo.CiscoIn.AgentName = _currAgentName;
                        } else {
                            ShowMessage(DialogType.Caution, Lang.global_msgError + ":" + _requestAgentRtn.msg);
                            return;
                        }
                        //}

                        break;
                    }
                }
            }
        }

        private async void Load_AgentTypeRatio(string wAgentCodeIn) {
            __agentTypeRatioRp = await __repository.GetAgentTypeRatioAsync(new GetAgentTypeRatioRt() {
                pAgentCodeIn = wAgentCodeIn//,
                                           //pEndYear = LoginInfo.wYearMth.Substring(0, 4),
                                           //pEndMonth = LoginInfo.wYearMth.Substring(4, 2),
                                           //pNumOfMonth = 3
            });
            if (__agentTypeRatioRp.wLst != null) {
                AgentTypeRatioList = new ObservableCollection<GetAgentTypeRatioResult>(__agentTypeRatioRp.wLst);
                int wAgentCount, wGamblersCount;
                wAgentCount = wGamblersCount = 0;
                decimal wAgentCapital, wGamblersCapital;
                wAgentCapital = wGamblersCapital = decimal.Zero;
                if (AgentTypeRatioList.Any()) {
                    wAgentCount = AgentTypeRatioList.Sum(s => s.wAgentCount) ?? 0;
                    wAgentCapital = AgentTypeRatioList.Sum(s => s.wAgentCapital) ?? 0;
                    wGamblersCount = AgentTypeRatioList.Sum(s => s.wGamblersCount) ?? 0;
                    wGamblersCapital = AgentTypeRatioList.Sum(s => s.wGamblersCapital) ?? 0;
                }

                if (wAgentCount + wGamblersCount > 0) {
                    wAgentCountRatio = (int)(((decimal)wAgentCount / (decimal)(wAgentCount + wGamblersCount)) * 100);
                    wGamblersCountRatio = (100 - wAgentCountRatio);
                }
                if (wAgentCapital + wGamblersCapital > 0) {
                    wAgentCapitalRatio = (int)((wAgentCapital / (wAgentCapital + wGamblersCapital)) * 100);
                    wGamblersCapitalRatio = (100 - wAgentCapitalRatio);
                }
            }
        }

        private async void Load_AgentSummary_FollowGrp(string pAgentCodeIn) {
            GetAgentFollowGroupDetailRp _rtn2 = await __repository.GetAgentFollowGroupDetail(pAgentCodeIn);
            if (_rtn2.msg == "OK" && _rtn2.wLst != null && _rtn2.wLst.Count() > 0) {
                MainResponseStaffLst = _rtn2.wLst.Where(x => x.wKey == "MAIN").ToList();
                BdGroupLst = _rtn2.wLst.Where(x => x.wKey == "BDGROUP").ToList();
                MarketResponseStaffLst = _rtn2.wLst.Where(x => x.wKey == "MARKET").ToList();
                OverseaResponseStaffLst = _rtn2.wLst.Where(x => x.wKey == "OVERSEA").ToList();
            }
        }

        private async void LoadAgentFollow(string pAgentCodeIn) {
            GetAgentFollowRt _rt = new GetAgentFollowRt {
                pAgentCodeIn = pAgentCodeIn,
                pDeptRid = 0,
                pStatus = 'A',
                pLineGrp = LoginInfo.wLineGrp,
                bPageNum = 1,
                bPageSize = 999999
            };

            GetAgentFollowDtl_ByAgentCodeInRt _rt2 = new GetAgentFollowDtl_ByAgentCodeInRt {
                pAgentCodeIn = pAgentCodeIn,
                pStatus = 'A'
            };

            var _Task_Follow = __repository.GetAgentFollowAsync(_rt);
            var _Task_Follow_Dtl = __repository.GetAgentFollowDtl_ByAgentCodeIn(_rt2);

            await Task.WhenAll(_Task_Follow, _Task_Follow_Dtl);


            GetAgentFollowRp _FollowRtn = await _Task_Follow;
            GetAgentFollowDtl_ByAgentCodeInRp _FollowDtlRtn = await _Task_Follow_Dtl;

            if (_FollowRtn.msg == "OK" && _FollowRtn.wLst != null && _FollowRtn.wLst.Count() > 0) {
                AgentFollowList = _FollowRtn.wLst.ToList();
            }

            if (_FollowDtlRtn.msg == "OK" && _FollowDtlRtn.wLst != null && _FollowDtlRtn.wLst.Count() > 0) {
                AgentFollowDtlList = _FollowDtlRtn.wLst.ToList();
            }

            List<AgentFollowListItem> _rtnlist = new List<AgentFollowListItem>();

            if (AgentFollowList != null && AgentFollowList.Count > 0) {
                bool _isStart = true;

                if (AgentFollowList != null) {
                    foreach (var item in AgentFollowList) {

                        if (AgentFollowDtlList != null && AgentFollowDtlList.Where(x => x.wAgentFollowRid.Equals(item.RowID)).ToList().Count > 0) {

                            UcAgentFollowViewModel _vm = new UcAgentFollowViewModel(__repository);
                            _vm.wTeamName = _isStart ? item.wTeamName : "|  " + item.wTeamName;

                            _vm.TeamStaffLst = AgentFollowDtlList.Where(x => x.wAgentFollowRid.Equals(item.RowID)).ToList();

                            _rtnlist.Add(new ViewModel.AgentFollowListItem {

                                UcAgentFollowVM = _vm
                            });

                            _isStart = false;
                        }
                    }
                }

                this.AgentFollowVMList = _rtnlist;
            }

        }

        private async void LoadIVRStatus(string pAgentCodeIn) {
            CheckAgentIVRResult = await GetAgentMobileStatus(pAgentCodeIn);
            if (CheckAgentIVRResult.data != null) {
                //IsActivated = (CheckAgentIVRResult.data.Where(w => w.status == "A").Any());
                if (CheckAgentIVRResult.data.Where(w => w.status == "A").Any()) {
                    CheckAgentMobileStatusBackgroundColor = new SolidColorBrush(Colors.Green);
                    CheckAgentMobileStatusContent = Lang.wActivated;
                } else if (CheckAgentIVRResult.data.Where(w => w.status == "I").Any()) {
                    CheckAgentMobileStatusBackgroundColor = new SolidColorBrush(Colors.Orange);
                    CheckAgentMobileStatusContent = Lang.wBinded;
                }
            }
        }

        private void Load_LookUp() {
            AgentTypeList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "AGENTTYPE" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            AgentTypeList.Insert(0, new mLookupModel() { wType = "AGENTTYPE", wSeqNo = -1, wCode = "", wTitle = "" });
        }

        private async void Load_AgentTypeRatioV2(string wAgentCodeIn) {
            //GetAgentTypeRatioV2Rp __agentTypeRatioV2Rp = await __repository.GetAgentTypeRatioV2Async(new GetAgentTypeRatioV2Rt() {
            //    pAgentCodeIn = wAgentCodeIn,
            //    pEndMonth = "",
            //    pEndYear = "",
            //    pNumOfMonth = 0
            //});
            //List<GetAgentTypeRatioV2Result> AgentTypeRatioV2Lst = new List<GetAgentTypeRatioV2Result>();
            //if (__agentTypeRatioV2Rp.wLst != null) {
            //    AgentTypeRatioV2Lst = __agentTypeRatioV2Rp.wLst.ToList();
            //    wAgentTypeV2 = AgentTypeRatioV2Lst.FirstOrDefault().wAgentType;
            //}
            wAgentTypeV2 = AgentSummaryData.wAgentType;
        }

        private async void Load_CustWinLossTran() {
            try {
                if (AgentSummaryData == null)
                    return;


                DateTime? _startDate = DateTime.Today;
                DateTime? _endDate = null;
                DateTime? _startDT = null;
                DateTime? _endDT = null;

                if (CustWinLossPeriodType == "ALL") {
                    _startDate = null;
                } else if (CustWinLossPeriodType == "WEEK" || string.IsNullOrEmpty(CustWinLossPeriodType)) {
                    _startDate = DateTime.Today.AddDays(-7).Date;
                } else if (CustWinLossPeriodType == "MONTH") {
                    _startDate = DateTime.Today.AddMonths(-1).Date;
                } else if (CustWinLossPeriodType == "YEAR") {
                    _startDate = DateTime.Today.AddYears(-1).Date;
                } else if (CustWinLossPeriodType == "48HRS") {
                    _startDate = DateTime.Today.AddDays(-2).Date;
                } else if (CustWinLossPeriodType == "DEFINED") {
                    _startDT = LastWinLoss_UcDateTimePeriodVM.wFmDateTime;
                    _endDT = LastWinLoss_UcDateTimePeriodVM.wToDateTime;
                } else {
                    _startDate = null;
                }
                IsLastestWinLossBusy = true;
                GetCustWinLossTranListRp _custWinLossTranRp = await __repository.GetCustWinLossTranList(new GetCustWinLossTranListRt() {
                    pAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                    pStartDate = _startDate,
                    pEndDate = _endDate,
                    pPlayType = CustWinLossPlayType,
                    pChipType = CustWinLossChipType,
                    pLineGrp = Share.Global.LoginInfo.wLineGrp,
                    pLocation = CustWinLossLocation,
                    pCompNo = CustWinLossCompany,
                    pCurrCode = CustWinLossCurrency,
                    pStartDT = _startDT,
                    pEndDT = _endDT,
                    bSort = _LastWinLoss_UcPagerVM.SortParam,
                    bPageNum = _LastWinLoss_UcPagerVM.PageNum,
                    bPageSize = _LastWinLoss_UcPagerVM.PageSize,
                    pWithHiddenPlay = wIsHiddenPlay_WL
                }); ;

                if (_custWinLossTranRp != null && _custWinLossTranRp.wLst != null && _custWinLossTranRp.wLst.Count() > 0) {
                    _LastWinLoss_UcPagerVM.RecordCount = _custWinLossTranRp.wLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                } else {
                    _LastWinLoss_UcPagerVM.RecordCount = 0;
                }

                CustWinLossTranDataList = new ObservableCollection<GetCustWinLossTranListResult>(_custWinLossTranRp.wLst);
                wTotalWinLoss = Func.GetValueByBase(CustWinLossTranDataList.Sum(e => e.wWinLossHKD) ?? 0).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
            } finally {
                IsLastestWinLossBusy = false;
            }
        }

        private async void Load_PokerCustWinLossTran() {
            try {
                if (AgentSummaryData == null)
                    return;

                DateTime? _startDate = DateTime.Today;
                if (PokerCustWinLossPeriodType == "ALL") {
                    _startDate = null;
                } else if (PokerCustWinLossPeriodType == "WEEK" || string.IsNullOrEmpty(PokerCustWinLossPeriodType)) {
                    _startDate = DateTime.Today.AddDays(-7).Date;
                } else if (PokerCustWinLossPeriodType == "MONTH") {
                    _startDate = DateTime.Today.AddMonths(-1).Date;
                } else if (PokerCustWinLossPeriodType == "YEAR") {
                    _startDate = DateTime.Today.AddYears(-1).Date;
                } else {
                    _startDate = null;
                }
                IsPokerLastestWinLossBusy = true;
                GetPokerCustWinLossTranListRp _custWinLossTranRp = await __repository.GetPokerCustWinLossTranList(new GetPokerCustWinLossTranListRt() {
                    pAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                    pStartDate = _startDate,
                    pEndDate = null,
                    pLineGrp = Share.Global.LoginInfo.wLineGrp,
                    bSort = _PokerLastWinLoss_UcPagerVM.SortParam,
                    bPageNum = _PokerLastWinLoss_UcPagerVM.PageNum,
                    bPageSize = _PokerLastWinLoss_UcPagerVM.PageSize
                });

                if (_custWinLossTranRp != null && _custWinLossTranRp.wLst != null && _custWinLossTranRp.wLst.Count() > 0) {
                    _PokerLastWinLoss_UcPagerVM.RecordCount = _custWinLossTranRp.wLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                } else {
                    _PokerLastWinLoss_UcPagerVM.RecordCount = 0;
                }

                PokerCustWinLossTranDataList = new ObservableCollection<GetPokerCustWinLossTranListResult>(_custWinLossTranRp.wLst);
                wPokerTotalWinLoss = Func.GetValueByBase(PokerCustWinLossTranDataList.Sum(e => e.WinLossAmt) ?? 0).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
            } finally {
                IsPokerLastestWinLossBusy = false;
            }
        }

        private async void Load_AgentCard() {
            //string _year = "2015";
            //string _month = "05";
            //if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
            //     var array = LoginInfo.wPeriodCodeIn.Split('_');
            //     _year = array[1].Substring(0, 4);
            //     _month = array[1].Substring(4, 2);
            //}
            try {
                IsMemberCardBusy = true;
                GetAgentCardInfoListRp _agentCardInfoListRp = await __repository.GetAgentCardInfoList(new GetAgentCardInfoListRt() {
                    pAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                    pCardCodeIn = "",
                    //pYear = UcTopDateVM.wYear,//__ucDateVM.wYear,
                    //pMonth = UcTopDateVM.wMonth,//__ucDateVM.wMonth
                    pYear = UcMCardDateVM.wYear,
                    pMonth = UcMCardDateVM.wMonth,
                    bSort = _AgentCard_UcPagerVM.SortParam,
                    bPageNum = _AgentCard_UcPagerVM.PageNum,
                    bPageSize = _AgentCard_UcPagerVM.PageSize
                });

                //AgentCardInfoDataList = new ObservableCollection<GetAgentCardInfoResult>(_agentCardInfoListRp.wLst.Where(p => p.wStatus == 'A'));
                AgentCardInfoDataList = new ObservableCollection<GetAgentCardInfoResult>(_agentCardInfoListRp.wLst);//wStatus == 'A'已經放到sp裡面
                foreach (var info in AgentCardInfoDataList) {
                    info.IsIDNoEnabled = true;
                    info.IsTelNoEnabled = true;
                }
                _AgentCard_UcPagerVM.RecordCount = AgentCardInfoDataList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
            } finally {
                IsMemberCardBusy = false;
            }
        }

        private async void Load_SunPosExp() {
            try {
                IsSunPosExpBusy = true;
                GetSunPosExpTranListRp _sunPosExpTranListRp = await __repository.GetSunPosExpTranList(new GetSunPosExpTranListRt() {
                    pAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                    pYear = UcSunPosExpDateVM.wYear,
                    pMonth = UcSunPosExpDateVM.wMonth,
                    bSort = SunPosExp_UcPagerVM.SortParam,
                    bPageNum = SunPosExp_UcPagerVM.PageNum,
                    bPageSize = SunPosExp_UcPagerVM.PageSize
                });

                if (_sunPosExpTranListRp != null) {
                    if (_sunPosExpTranListRp.msg == "OK") {
                        if (_sunPosExpTranListRp.wRecordCount > 0) {
                            SunPosExpTranList = new ObservableCollection<GetSunPosExpTranListResult>(_sunPosExpTranListRp.wLst);
                            SunPosExp_UcPagerVM.RecordCount = _sunPosExpTranListRp.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        } else {
                            SunPosExp_UcPagerVM.RecordCount = 0;
                            if (SunPosExpTranList != null)
                                SunPosExpTranList.Clear();
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _sunPosExpTranListRp.msg);
                    }
                }

            } finally {
                IsSunPosExpBusy = false;
            }
        }

        private async void Load_Remittance() {
            try {
                IsRemittanceBusy = true;
                GetRemittanceTranListRp _RemittanceTranListRp = await __repository.GetRemittanceTranList(new GetRemittanceTranListRt() {
                    pLocation = "",
                    pCompNo = 0,
                    bCageCodeIn = "",
                    pAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                    pFromDate = DateTime.Today.AddDays(-90),
                    pToDate = DateTime.Today,
                    pTranType = "",
                    pRefNo = "",
                    pExchangeStatus = "",
                    pLineGrp = "",
                    bSort = "",
                    bPageNum = Remittance_UcPagerVM.PageNum,
                    bPageSize = Remittance_UcPagerVM.PageSize,
                });

                RemittanceTranList = new ObservableCollection<GetRemittanceTranListResult>(_RemittanceTranListRp.wLst);
                _Remittance_UcPagerVM.RecordCount = RemittanceTranList.Select(s => s.wCnt).FirstOrDefault() ?? 0;
            } finally {
                IsRemittanceBusy = false;
            }
        }

        private async void Load_RemittanceLabel() {
            try {
                GetRemittanceLabelRp _GetRemittanceLabelRp = await __repository.GetRemittanceLabelAsync(new GetByAgentCodeIn() {
                    pAgentCodeIn = AgentSummaryData.wAgentCodeIn
                });

                RemittanceLabelList = new ObservableCollection<GetRemittanceLabelResult>(_GetRemittanceLabelRp.wLst);
            } finally {
            }
        }

        public async void Load_AgentData(string pAgentCodeIn) {
            CreditControlAgent = null;
            try {
                GetCreditControlAgentRp _u = await __repository.GetCreditControlAgentAsync(new GetCreditControlAgentRt() {
                    pAgentCodeIn = pAgentCodeIn,
                });

                if (_u.wRecordCount > 0) {
                    CreditControlAgent = _u.wLst.FirstOrDefault();
                } else {
                    CreditControlAgent = null;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }


        private async void Load_AgentRollingAmt() {
            //string _year = PeriodDateTime.ToString("yyyy");
            //string _month = PeriodDateTime.ToString("MM");
            try {
                IsRollingAmtBusy = true;
                GetAgentSummary_RollingAmtRp _agentRollingAmtListRp = await __repository.GetAgentSummary_RollingAmt(new GetAgentSummary_RollingAmtRt() {
                    pAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                    pCompNo = __UcCompanyVM.wCompNo,
                    pLocationGrp = __UcCompanyVM.SelectedLocation.wLocationGrp,
                    pYearMth = __UcDateVM.wYearMth,
                    pPlayMethod = PlayMethod,
                    pShowSubLevel = wRbStanda ? "N" : "Y",
                    pIncludeProgramRolling = ProgramRolling,
                    pWithHiddenPlay = wIsHiddenPlay_Rb

                });

                AgentSummary_RollingAmtDataList = new ObservableCollection<GetAgentSummary_RollingAmtResult>(_agentRollingAmtListRp.wLst);

                GetAgentSummary_CreditRollRatioRp _agentSummary_CreditRollRatioRp = await __repository.GetAgentSummary_CreditRollRatioAsync(new GetAgentSummary_CreditRollRatioRt() {
                    pAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                    pYear = __UcDateVM.wYear,
                    pMonth = __UcDateVM.wMonth
                });

                if (_agentSummary_CreditRollRatioRp.wLst != null)
                    wCreditRollRatio = _agentSummary_CreditRollRatioRp.wLst.FirstOrDefault().wCreditRatio ?? 0;
            } finally {
                IsRollingAmtBusy = false;
            }
        }

        private async void Load_CustLst() {
            try {
                IsCustomerBusy = true;
                GetCustomerUC_AgentRt _custUCRt = new GetCustomerUC_AgentRt() { pAgentCodeIn = AgentSummaryData.wAgentCodeIn, pGroup = string.Empty, pRollTranNo = string.Empty };
                GetCustomerUC_AgentRp _custUCRp = await __repository.GetCustomerUC(_custUCRt);
                if (_custUCRp.msg == "OK") {
                    CustomerDataList_All = new ObservableCollection<GetCustomer_UserControlResult>(_custUCRp.wCustomerLst);
                    CustomerDataList = new ObservableCollection<GetCustomer_UserControlResult>(_custUCRp.wCustomerLst.Take(200));
                } else {
                    CustomerDataList_All = new ObservableCollection<GetCustomer_UserControlResult>();
                    CustomerDataList = new ObservableCollection<GetCustomer_UserControlResult>();
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _custUCRp.msg);
                }
            } finally {
                IsCustomerBusy = false;
            }
        }

        public async void Load_AgentMDBoss(string pAgentCodeIn) {
            AgentSummary_MDBoss = null;
            try {
                IsMDBossBusy = true;
                GetAgentSummary_MDBossRp _u = await __repository.GetAgentSummary_MDBoss(new GetAgentSummary_MDBossRt() {
                    pAgentCodeIn = pAgentCodeIn,
                });

                if (_u.wRecordCount > 0) {
                    AgentSummary_MDBoss = _u.wLst.FirstOrDefault();
                    UcPhotoVM_MDBoss.wRefRID = AgentSummary_MDBoss.RowID;
                } else {
                    AgentSummary_MDBoss = null;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                IsMDBossBusy = false;
            }
        }

        private ICommand _editCustomerCommand;

        public ICommand EditCustomerCommand {
            get {
                if (_editCustomerCommand == null) {
                    _editCustomerCommand = new RelayCommand<object>(EditCustomer);
                }
                return _editCustomerCommand;
            }
        }

        private void EditCustomer(object data) {
            try {
                CreatePopup("RollsMary.Agent.dll", "RollsMary.Agent.View.CustomerDtlView", "", new EditCustomerMessage { RowId = SelectedCustItemData.RowID, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.CUSTOMERDTL, bAgentCodeIn = AgentCodeIn }, true, ActionType.EDIT, true, true);
                Load_CustLst();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
            //CreatePage("RollsMary.Agent.dll", "RollsMary.Agent.View.CustomerDtlView", "CUSTOMERDTL", new EditCustomerMessage { RowId = SelectedCustItemData.RowID, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.CUSTOMERDTL,bAgentCodeIn = AgentCodeIn }, ActionType.EDIT, true);
        }

        private async void Load_AgentDoc() {
            try {
                IsAgentDocBusy = true;
                GetDocumentByRefRidRp _docRp = await __repository.GetDocumentByRefRid(new GetDocumentByRefRidRt() {
                    pRefRID = AgentSummaryData.RowID,
                    pCategory = FileCategory.AGENT.ToString()
                });
                if (_docRp.msg == "OK") {
                    AgentDocList = new ObservableCollection<GetDocumentByRefRidResult>();
                    List<GetDocumentByRefRidResult> _lst = new List<GetDocumentByRefRidResult>(_docRp.wLst.Where(x => !x.wType.Contains("SIX_CONTRACTS")).ToList());
                    //轉類型
                    ChangNotInFileTypeLstToOther(_lst);
                    AgentDocList = new ObservableCollection<GetDocumentByRefRidResult>(_lst);
                } else {
                    AgentDocList = new ObservableCollection<GetDocumentByRefRidResult>();
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _docRp.msg);
                }
            } finally {
                IsAgentDocBusy = false;
            }
        }

        private async void Load_AgentRelatedDoc() {
            try {
                IsAgentRelatedDocBusy = true;
                RelatedFileTypeList = new ObservableCollection<Option>();

                GetAgentContractLstRp _docRp = await __repository.GetAgentContractLst(new GetAgentContractLstRt() {
                    pAgentCodeIn = AgentSummaryData.RowID.ToString(),
                    pStatus = ' ',
                    pLangCd = LoginInfo.wUsrSysLang,
                    pPageNum = 1,
                    pPageSize = 9999
                });

                if (_docRp.msg == "OK") {
                    AgentRelatedDocList = new ObservableCollection<GetAgentContractLstResult>();
                    List<GetAgentContractLstResult> _lst = new List<GetAgentContractLstResult>(_docRp.wLst.ToList());
                    ObservableCollection<GetAgentContractLstResult> _beGrpList = new ObservableCollection<GetAgentContractLstResult>(_lst);

                    OrgRelatedFileTypeList = new ObservableCollection<Option>();
                    ObservableCollection<Option> _optLst = new ObservableCollection<Option>();
                    if (SysInfo.mCRMDBLookup.Where(x => x.wType == "SIX_CONTRACTS").Count() > 0) {
                        var grp = _beGrpList.Where(x => x.wStatus == 'A').GroupBy(x => x.wType)
                                            .Select(g => new { grpKey = g.Key, Count = g.Count() });

                        foreach (var item in SysInfo.mCRMDBLookup.Where(x => x.wType == "SIX_CONTRACTS").ToList()) {
                            OrgRelatedFileTypeList.Add(new Option() { Title = item.wTitle, Key = item.wType + "_" + item.wCode });
                            _optLst.Add(new Option() { Title = item.wTitle, Key = item.wType + "_" + item.wCode, wDescr = (grp.Where(g => g.grpKey == item.wType + "_" + item.wCode).FirstOrDefault()) != null ? grp.Where(g => g.grpKey == item.wType + "_" + item.wCode).FirstOrDefault().Count.ToString() : 0.ToString() });
                        }
                        //var grp = _beGrpList.Where(x => x.wStatus == 'A').GroupBy(x => x.wType)
                        //                    .Select(g => new { grpKey = g.Key, Count = g.Count() });


                        //foreach (var item in _optLst.ToList()) {
                        //    if (grp.Where(g => g.grpKey == item.Key).Any()) {
                        //        item.Title += "(" + grp.Where(g => g.grpKey == item.Key).FirstOrDefault().Count.ToString() + ")";
                        //    } else {
                        //        item.Title += "(0)";
                        //    }
                        //}
                        RelatedFileTypeList = _optLst;
                    }
                    AgentRelatedDocList = new ObservableCollection<GetAgentContractLstResult>(_lst);
                    FilterRelatedDocFileType = (SysInfo.mCRMDBLookup.Where(x => x.wType == "SIX_CONTRACTS").Select(s => s.wType).FirstOrDefault() ?? "") + "_" +
                                                 SysInfo.mCRMDBLookup.Where(x => x.wType == "SIX_CONTRACTS").Select(s => s.wCode).FirstOrDefault() ?? "";

                } else {
                    AgentRelatedDocList = new ObservableCollection<GetAgentContractLstResult>();
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _docRp.msg);
                }
            } finally {
                IsAgentRelatedDocBusy = false;
            }
        }

        private UcCompanyViewModel __UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (__UcCompanyVM == null) {
                    __UcCompanyVM = new UcCompanyViewModel();
                    __UcCompanyVM.IsShowCurrCode = false;
                    __UcCompanyVM.IsShowLocation = true;
                    __UcCompanyVM.wCompNo = 0;
                    __UcCompanyVM.wLocationText = Lang.txtArea;
                    //  __UcCompanyVM.PropertyChanged += __UcCompanyVM_PropertyChanged;
                }
                return __UcCompanyVM;
            }
        }

        private UcDateViewModel __UcTopDateVM;

        public UcDateViewModel UcTopDateVM {
            get {
                if (__UcTopDateVM == null) {
                    __UcTopDateVM = new UcDateViewModel();
                    __UcTopDateVM.IsShowDate = false;
                    __UcTopDateVM.IsShowYear = false;
                    __UcTopDateVM.IsShowYearMth = true;
                    if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
                        var array = LoginInfo.wPeriodCodeIn.Split('_');
                        if (array.Length > 1) {
                            __UcTopDateVM.wYearMth = array[1];
                        }
                    } else {
                        __UcTopDateVM.wYearMth = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE_YEARMTH);
                    }
                    __UcTopDateVM.PropertyChanged += __UcTopDateVM_PropertyChanged;
                }
                return __UcTopDateVM;
            }
        }

        private void __UcTopDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wYear":
                case "wMonth":
                    Preload();
                    break;

                default:
                    break;
            }
        }

        private UcDateViewModel __UcDateVM;

        public UcDateViewModel UcDateVM {
            get {
                if (__UcDateVM == null) {
                    __UcDateVM = new UcDateViewModel();
                    __UcDateVM.IsShowDate = false;
                    __UcDateVM.IsShowYear = false;
                    __UcDateVM.IsShowYearMth = true;
                    __UcDateVM.wDate = LoginInfo.wInputDate;
                    __UcDateVM.wYearMth = LoginInfo.wYearMth;
                }
                return __UcDateVM;
            }
        }

        private void Load_Files() {
            IsAgentDocChangePhoto = true;
            IsAgentDocChangePassport = true;
            IsAgentDocChangeID = true;
            IsAgentDocChangeApplicaion = true;
            IsAgentDocChangeSignature = true;
            Load_AgentDoc();
            Load_AgentRelatedDoc();
            UcAgentPhotoVM.wRefRID = AgentSummaryData.RowID;
            UcAgentIDVM.wRefRID = AgentSummaryData.RowID;
            UcAgentPassportVM.wRefRID = AgentSummaryData.RowID;
            UcAgentApplicationVM.wRefRID = AgentSummaryData.RowID;
            UcAgentSignatureVM.wRefRID = AgentSummaryData.RowID;
        }

        private async void Load_AgentSummary_ALLIOUTrace() {
            try {
                string _agentCodeIn = AgentSummaryData.wAgentCodeIn;
                string _includeTraceType = "";
                _includeTraceType = ((SelectedIOUTraceIncl_IOU) ? "|IOU|" : "") +
                                    ((SelectedIOUTraceIncl_CashIOU) ? "|CIOU|" : "") +
                                    ((SelectedIOUTraceIncl_Operate) ? "|Y|" : "") +
                                    ((SelectedIOUTraceIncl_Foreign) ? "|F|" : "");
                DateTime? _startDate = DateTime.Today;
                if (CreditControlPeriodType == "ALL") {
                    _startDate = null;
                } else if (CreditControlPeriodType == "WEEK" || string.IsNullOrEmpty(CreditControlPeriodType)) {
                    _startDate = DateTime.Today.AddDays(-7).Date;
                } else if (CreditControlPeriodType == "MONTH") {
                    _startDate = DateTime.Today.AddMonths(-1).Date;
                } else if (CreditControlPeriodType == "YEAR") {
                    _startDate = DateTime.Today.AddYears(-1).Date;
                } else {
                    _startDate = null;
                }
                IsCreditControlBusy = true;
                GetAgentSummary_ALLIOUTraceRp _allIOUTraceRp = await __repository.GetAgentSummary_ALLIOUTrace(new GetAgentSummary_ALLIOUTraceRt() {
                    pAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                    pDnAgentCodeIn = "",
                    pShow2ndShareIOU = Show2ndShareHolderIOU ? "Y" : "N",
                    pStartDateTime = _startDate,
                    pIncludeTraceType = _includeTraceType,
                    bSort = _ALLIOUTrace_UcPagerVM.SortParam,
                    bPageNum = _ALLIOUTrace_UcPagerVM.PageNum,
                    bPageSize = _ALLIOUTrace_UcPagerVM.PageSize
                });

                AgentSummary_ALLIOUTraceDataList = new ObservableCollection<GetAgentSummary_AllIOUTraceResult>(_allIOUTraceRp.wLst);
                _ALLIOUTrace_UcPagerVM.RecordCount = AgentSummary_ALLIOUTraceDataList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
            } finally {
                IsCreditControlBusy = false;
            }
        }

        private async void Load_AgentSummary_CreditInfo() {
            IsCreditStatusBusy = true;
            try {
                string _wAgentCodeIn = AgentSummaryData.wAgentCodeIn;
                GetAgentSummary_CreditRt _pRt = new GetAgentSummary_CreditRt() { pAgentCodeIn = _wAgentCodeIn, pIsUpAgent = "N" };
                var _Task_UpLvInfo = __repository.GetAgentSummary_UpLvInfoAsync(new GetAgentSummary_UpLvInfoRt() {
                    bCageCodeIn = LoginInfo.wCageCodeIn,
                    pAgentCodeIn = _wAgentCodeIn,
                    pShow2ndShareIOU = Show2ndShareHolderIOU ? "Y" : "N"
                });
                var _Task_Credit = __repository.GetAgentSummaryCredit_UpLvlAsync(_pRt);
                var _Task_CreditDtl = __repository.GetAgentSummaryCredit_UpLvl_DtlAsync(_pRt);
                var _Task_AgentLevel = __repository.GetAgentSummaryCredit_UpLvl_AgentLevelAsync(_pRt);
                var _Task_MonthlyInterest = __repository.GetMonthlyInterestAsync(new GetMonthlyInterestRt() { pAgentCodeIn = _wAgentCodeIn, pStatus = "A" });

                await Task.WhenAll(_Task_UpLvInfo, _Task_Credit, _Task_CreditDtl, _Task_AgentLevel, _Task_MonthlyInterest);

                GetAgentSummary_UpLvInfoRp _UpLvInfo = await _Task_UpLvInfo;
                GetAgentSummaryCredit_UpLvlRp _Credit = await _Task_Credit;
                GetAgentSummaryCredit_UpLvl_DtlRp _CreditDtl = await _Task_CreditDtl;
                GetAgentSummaryCredit_UpLvl_AgentLevelRp _CreditAgentLv = await _Task_AgentLevel;
                GetMonthlyInterestRp _MonthlyInterest = await _Task_MonthlyInterest;

                PopMonthlyInterest = new ObservableCollection<GetMonthlyInterestResult>(_MonthlyInterest.wLst);
                //Convert List

                if (_UpLvInfo.wRecordCount > 0 || _Credit.wRecordCount > 0 || _CreditDtl.wRecordCount > 0 || _CreditAgentLv.wRecordCount > 0) {
                    //Set Table
                    new Task(() => Cal_CreditSummary(_wAgentCodeIn, _Credit.wLst.ToList(), (_CreditDtl.wLst == null) ? null : _CreditDtl.wLst.ToList(), (_CreditAgentLv.wLst == null) ? null : _CreditAgentLv.wLst.ToList(), false)).Start();

                    AgentSummaryCreditInfoDataList = new ObservableCollection<AgentSummaryCreditInfoModel>();

                    /*
                     * 股本       --SO
                     * 月息       --M
                     * 娛樂場額   --CASINOCREDITAMT
                     * 信貸額     --CREDITAMT
                     * U可簽額    --CREDITAMTU
                     * POKER額    --CREDITAMTPOKER
                     * 個人借貸   --CASHTYPECH
                     * 凍結       --FREEZE
                     * 消費信用額 --EXPCREDITAMT
                     *
                     * 海外       --FOREIGN
                     * 營運       --OPERATE
                     */

                    string[] _InfoType = new string[] {
                "SO"
                ,"M"
                ,"CASINOCREDITAMT"
                ,"CREDITAMT"
                ,"CREDITAMTU"
                ,"CREDITAMTPOKER"
                ,"CASHTYPECH"
                ,"FREEZE"
                ,"EXPCREDITAMT"
                ,"FOREIGN"
                ,"OPERATE"};

                    GetAgentSummaryCredit_UpLvlResult _Credit_data = _Credit.wLst.Where(q => q.wAgentCodeIn == _wAgentCodeIn).FirstOrDefault();
                    List<GetAgentSummaryCredit_UpLvl_AgentLevelResult> _CreditAgentLv_data = _CreditAgentLv.wLst.Where(q => q.wLvlAgentCodeIn == _wAgentCodeIn).ToList();

                    foreach (GetAgentSummary_UpLvInfoResult record in _UpLvInfo.wLst.Where(q => q.wAgentCodeIn == _wAgentCodeIn && q.wGroupType == string.Empty)) {
                        #region IOU Query

                        // IOU =========================================================
                        var _iouline = from a1 in _CreditDtl.wLst
                                       join a2 in _CreditAgentLv_data on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                       where a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "IOU" && a1.wTranType == "SO"
                                       select new { a1.wAgentCodeIn, a1.wExpriedDay, a1.wOutstanding };

                        var _iou = _iouline.Where(q => q.wAgentCodeIn == _wAgentCodeIn).Select(s => new { s.wExpriedDay, s.wOutstanding });

                        // U IOU =========================================================
                        var _Uiouline = from a1 in _CreditDtl.wLst
                                        join a2 in _CreditAgentLv_data on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                        where a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "IOU" && new string[] { "IO", "CIO" }.Contains(a1.wTranType)
                                        select new { a1.wAgentCodeIn, a1.wExpriedDay, a1.wOutstanding };

                        var _Uiou = _Uiouline.Where(q => q.wAgentCodeIn == _wAgentCodeIn).Select(s => new { s.wExpriedDay, s.wOutstanding });

                        // P IOU =========================================================
                        var _Piouline = from a1 in _CreditDtl.wLst
                                        join a2 in _CreditAgentLv_data on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                        where a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "IOU" && new string[] { "PO" }.Contains(a1.wTranType)
                                        select new { a1.wAgentCodeIn, a1.wExpriedDay, a1.wOutstanding };

                        var _Piou = _Piouline.Where(q => q.wAgentCodeIn == _wAgentCodeIn).Select(s => new { s.wExpriedDay, s.wOutstanding });

                        // CH IOU =========================================================
                        var _CHiou = from a1 in _CreditDtl.wLst
                                     where a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "CH" && a1.wAgentCodeIn == _wAgentCodeIn
                                     select new { a1.wExpriedDay, a1.wOutstanding };

                        // F/Y IOU =========================================================
                        var _FYiouline = from a1 in _CreditDtl.wLst
                                         join a2 in _CreditAgentLv_data on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                         where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && (a1.wIOUType == "FIOU" || a1.wIOUType == "YIOU")
                                         select new { a1.wIOUType, a1.wAgentCodeIn, a1.wExpriedDay, a1.wOutstanding };

                        var _FYiou = _FYiouline.Where(q => q.wAgentCodeIn == _wAgentCodeIn).Select(s => new { s.wIOUType, s.wExpriedDay, s.wOutstanding });

                        // F/Y IOU Loan =========================================================
                        var _FYiouline_loan = from a1 in _CreditDtl.wLst
                                              join a2 in _CreditAgentLv_data on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                              where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && (a1.wTranType != "CWO" && a1.wTranType != "TSO") && a1.wIsCheckOut == "Y" && (a1.wIOUType == "FIOU" || a1.wIOUType == "YIOU")
                                              select new { a1.wIOUType, a1.wAgentCodeIn, a1.wExpriedDay, a1.wOutstanding };

                        var _FYiou_loan = _FYiouline_loan.Where(q => q.wAgentCodeIn == _wAgentCodeIn).Select(s => new { s.wIOUType, s.wExpriedDay, s.wOutstanding });

                        // F/Y IOU Store =========================================================
                        var _FYiouline_Store = from a1 in _CreditDtl.wLst
                                               join a2 in _CreditAgentLv_data on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                               where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && (a1.wTranType == "CWO" || a1.wTranType == "TSO") && a1.wIsCheckOut == "Y" && (a1.wIOUType == "FIOU" || a1.wIOUType == "YIOU")
                                               select new { a1.wIOUType, a1.wAgentCodeIn, a1.wOutstanding };

                        var _FHiou_Store = _FYiouline_Store.Where(q => q.wAgentCodeIn == _wAgentCodeIn).Select(s => new { s.wIOUType, s.wOutstanding });

                        // F/Y IOU Not Settle =========================================================
                        var _FYiouline_NSettle = from a1 in _CreditDtl.wLst
                                                 join a2 in _CreditAgentLv_data on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                                 where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && (a1.wTranType != "CWO" && a1.wTranType != "TSO") && a1.wIsCheckOut == "N" && (a1.wIOUType == "FIOU" || a1.wIOUType == "YIOU")
                                                 select new { a1.wIOUType, a1.wAgentCodeIn, a1.wOutstanding };

                        var _FYiou_NSettle = _FYiouline_NSettle.Where(q => q.wAgentCodeIn == _wAgentCodeIn).Select(s => new { s.wIOUType, s.wOutstanding });

                        #endregion IOU Query

                        foreach (string InfoType in _InfoType) {
                            switch (InfoType) {
                                #region 股本

                                case "SO":
                                    AgentSummaryCreditInfoDataList.Add(new AgentSummaryCreditInfoModel() {
                                        wTypeCode = InfoType,
                                        wType = Lang.global_txtIOUTran_SO,
                                        wAmount = _Credit_data.wCapitalAmt,

                                        wIOUNotExpired = _iouline.Where(q => q.wExpriedDay >= 0).Select(s => s.wOutstanding).Sum(),
                                        wVis_IOUNotExpired_p = true,
                                        wIOUNotExpired_p = _iou.Where(q => q.wExpriedDay >= 0).Select(s => s.wOutstanding).Sum(),

                                        wIOUExpired = _iouline.Where(q => q.wExpriedDay < 0).Select(s => s.wOutstanding).Sum(),
                                        wVis_IOUExpired_p = true,
                                        wIOUExpired_p = _iou.Where(q => q.wExpriedDay < 0).Select(s => s.wOutstanding).Sum(),

                                        wIOU = _iouline.Select(s => s.wOutstanding).Sum(),
                                        wVis_IOU_p = true,
                                        wIOU_p = _iou.Select(s => s.wOutstanding).Sum(),

                                        wBalance = _Credit_data.wCapitalAmt
                                        + _Credit_data.wMthInterestAmt
                                        + _Credit_data.wMasterCasinoCreditAmt
                                        + _Credit_data.wNonGroupCreditAmt
                                        - _iouline.Select(s => s.wOutstanding).Sum()
                                    });
                                    break;

                                #endregion 股本

                                #region 月息

                                case "M":
                                    AgentSummaryCreditInfoDataList.Add(new AgentSummaryCreditInfoModel() {
                                        wTypeCode = InfoType,
                                        wType = Lang.global_txtCapitalTranM,
                                        wAmount = _Credit_data.wMthInterestAmt
                                    });
                                    break;

                                #endregion 月息

                                #region 娛樂場額

                                case "CASINOCREDITAMT":
                                    AgentSummaryCreditInfoDataList.Add(new AgentSummaryCreditInfoModel() {
                                        wTypeCode = InfoType,
                                        wType = Lang.global_txtCasinoCreditAmt,
                                        wAmount = _Credit_data.wMasterCasinoCreditAmt
                                    });
                                    break;

                                #endregion 娛樂場額

                                #region 信貸額

                                case "CREDITAMT":
                                    AgentSummaryCreditInfoDataList.Add(new AgentSummaryCreditInfoModel() {
                                        wTypeCode = InfoType,
                                        wType = Lang.txtCredit,
                                        wAmount = _Credit_data.wNonGroupCreditAmt
                                    });
                                    break;

                                #endregion 信貸額

                                #region U可簽額

                                case "CREDITAMTU":
                                    AgentSummaryCreditInfoDataList.Add(new AgentSummaryCreditInfoModel() {
                                        wTypeCode = InfoType,
                                        wType = Lang.global_txtCreditAmtU,
                                        wAmount = _Credit_data.wCreditCapitalAmt,

                                        wIOUNotExpired = _Uiouline.Where(q => q.wExpriedDay >= 0).Select(s => s.wOutstanding).Sum(),
                                        wVis_IOUNotExpired_p = true,
                                        wIOUNotExpired_p = _Uiou.Where(q => q.wExpriedDay >= 0).Select(s => s.wOutstanding).Sum(),

                                        wIOUExpired = _Uiouline.Where(q => q.wExpriedDay < 0).Select(s => s.wOutstanding).Sum(),
                                        wVis_IOUExpired_p = true,
                                        wIOUExpired_p = _Uiou.Where(q => q.wExpriedDay < 0).Select(s => s.wOutstanding).Sum(),

                                        wIOU = _Uiouline.Select(s => s.wOutstanding).Sum(),
                                        wVis_IOU_p = true,
                                        wIOU_p = _Uiou.Select(s => s.wOutstanding).Sum(),

                                        wBalance = _Credit_data.wCreditCapitalAmt - _Uiouline.Select(s => s.wOutstanding).Sum(),
                                        wURemark = _Credit_data.wURemark
                                    });
                                    if (string.IsNullOrEmpty(_Credit_data.wURemark)) {
                                        CreditAmtFirstWidth = 100;
                                    } else if (_Credit_data.wURemark == "PAUSE,CIOU") {
                                        CreditAmtFirstWidth = 160;
                                    } else {
                                        CreditAmtFirstWidth = 120;
                                    }
                                    break;

                                #endregion U可簽額

                                #region POKER額

                                case "CREDITAMTPOKER":
                                    AgentSummaryCreditInfoDataList.Add(new AgentSummaryCreditInfoModel() {
                                        wTypeCode = InfoType,
                                        wType = Lang.global_txtCreditAmtPOKER,
                                        wAmount = _Credit_data.wCreditCapitalAmt,

                                        wIOUNotExpired = _Piouline.Where(q => q.wExpriedDay >= 0).Select(s => s.wOutstanding).Sum(),
                                        wVis_IOUNotExpired_p = true,
                                        wIOUNotExpired_p = _Uiou.Where(q => q.wExpriedDay >= 0).Select(s => s.wOutstanding).Sum(),

                                        wIOUExpired = _Piouline.Where(q => q.wExpriedDay < 0).Select(s => s.wOutstanding).Sum(),
                                        wVis_IOUExpired_p = true,
                                        wIOUExpired_p = _Uiou.Where(q => q.wExpriedDay < 0).Select(s => s.wOutstanding).Sum(),

                                        wIOU = _Piouline.Select(s => s.wOutstanding).Sum(),
                                        wVis_IOU_p = true,
                                        wIOU_p = _Uiou.Select(s => s.wOutstanding).Sum(),

                                        wBalance = _Credit_data.wCreditCapitalAmt - _Piouline.Select(s => s.wOutstanding).Sum()
                                    });
                                    break;

                                #endregion U可簽額

                                #region 個人借貸

                                case "CASHTYPECH":
                                    AgentSummaryCreditInfoDataList.Add(new AgentSummaryCreditInfoModel() {
                                        wTypeCode = InfoType,
                                        wType = Lang.global_optCashType_CH,
                                        wAmount = _Credit_data.wCashLoanAmt,

                                        wIOUNotExpired = _CHiou.Where(q => q.wExpriedDay >= 0).Select(s => s.wOutstanding).Sum(),

                                        wIOUExpired = _CHiou.Where(q => q.wExpriedDay < 0).Select(s => s.wOutstanding).Sum(),

                                        wIOU = _CHiou.Select(s => s.wOutstanding).Sum(),

                                        wBalance = _Credit_data.wCashLoanAmt - _CHiou.Select(s => s.wOutstanding).Sum()
                                    });
                                    break;

                                #endregion 個人借貸

                                #region 凍結

                                case "FREEZE":
                                    AgentSummaryCreditInfoDataList.Add(new AgentSummaryCreditInfoModel() {
                                        wTypeCode = InfoType,
                                        wType = Lang.global_txtIOUFreeze,
                                        wAmount = (from a1 in _CreditDtl.wLst
                                                   join a2 in _CreditAgentLv_data on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                                   where a1.wIsFreeze == "Y"
                                                   select a1.wOutstanding).Sum(),
                                        wVis_Amount_p = true,
                                        wAmount_p = (from a1 in _CreditDtl.wLst
                                                     where a1.wIsFreeze == "Y" && a1.wAgentCodeIn == _wAgentCodeIn
                                                     select a1.wOutstanding).Sum()
                                    });
                                    break;

                                #endregion 凍結

                                #region 消費信用額

                                case "EXPCREDITAMT":

                                    /*  1. 當沒有Marker的時候：股本ｘ５％ ＋ 當月未提取月息利息ｘ１００％ + 批額ｘ２％
                                        2. 當有Marker [已用月息轉碼]但沒有過期M的時候：股本ｘ５％＋批額ｘ２％+當月未提取月息利息ｘ１００％
                                        3. 當有過期M的時候: (批額＋股本＋月息存款－過期M-U可簽M)ｘ２％
                                        註明：批額包括Ｕ額＋營運額
                                    */
                                    // 消費信用額
                                    decimal _expCreditAmt = 0, _OutStandingMthInterest = 0, _2Percent = (decimal)2 / 100, _5Percent = (decimal)5 / 100;

                                    // Marker, Expired Marker, Expired U Marker
                                    decimal _IOULineAmt = _iouline.Select(s => s.wOutstanding).Sum() ?? 0;
                                    decimal _IOULineExpiredAmt = _iouline.Where(q => q.wExpriedDay < 0).Select(s => s.wOutstanding).Sum() ?? 0;
                                    decimal _IOUULineExpiredAmt = _CHiou.Where(q => q.wExpriedDay < 0).Select(s => s.wOutstanding).Sum() ?? 0;

                                    // 批額, Ｕ額, 營運額
                                    decimal _CreditAmt = _Credit_data.wNonGroupCreditAmt ?? 0;
                                    decimal _CreditUAmt = _Credit_data.wCreditCapitalAmt ?? 0;
                                    decimal _CreditAmtYellow = 0;

                                    // 股本
                                    decimal _CapitalAmt = _Credit_data.wCapitalAmt ?? 0;

                                    //月息存款
                                    decimal _MthInterestAmt = _Credit_data.wMthInterestAmt ?? 0;

                                    if (_MonthlyInterest.wRecordCount > 0) {
                                        _OutStandingMthInterest = _MonthlyInterest.wLst.Sum(s => s.wConfrimInterestAmount) + (decimal)_MonthlyInterest.wLst.Sum(s => s.wConfrimPoint);
                                        _OutStandingMthInterest = (decimal)_OutStandingMthInterest / 10000;
                                    }

                                    if (_Credit_data.wURemark == "PAUSE") {
                                        _expCreditAmt = 0;
                                    } else {
                                        if ((_IOULineAmt + _IOULineExpiredAmt) == 0) {
                                            _expCreditAmt = (_CapitalAmt * _5Percent)
                                                          + _OutStandingMthInterest
                                                          + ((_CreditAmt + _CreditUAmt + _CreditAmtYellow) * _2Percent);
                                        } else if (_IOULineAmt > 0 && _IOULineExpiredAmt == 0) {
                                            _expCreditAmt = ((_CapitalAmt * _5Percent)
                                                          + ((_CreditAmt + _CreditUAmt + _CreditAmtYellow) * _2Percent)
                                                          + _OutStandingMthInterest);
                                        } else if (_IOULineExpiredAmt > 0) {
                                            _expCreditAmt = (_CreditAmt + _CreditUAmt + _CreditAmtYellow
                                                          + _CapitalAmt
                                                          + _MthInterestAmt
                                                          - _IOULineExpiredAmt
                                                          - _IOUULineExpiredAmt) * _2Percent;
                                        }
                                    }

                                    AgentSummaryCreditInfoDataList.Add(new AgentSummaryCreditInfoModel() {
                                        wTypeCode = InfoType,
                                        wType = Lang.txtExpCreditAmt,

                                        wAmount = _expCreditAmt < 0 ? 0 : _expCreditAmt,
                                        wVis_Amount_p = true,
                                        wAmount_p = _OutStandingMthInterest
                                    });
                                    break;

                                #endregion 消費信用額

                                #region 海外

                                case "FOREIGN":
                                    AgentSummaryCreditInfoDataList.Add(new AgentSummaryCreditInfoModel() {
                                        wTypeCode = InfoType,
                                        wType = Lang.global_txtForeign,

                                        wAmount = _Credit_data.wCreditAmtForeign,

                                        wIOUNotExpired = _FYiouline.Where(q => q.wExpriedDay >= 0 && q.wIOUType == "FIOU").Select(s => s.wOutstanding).Sum(),
                                        wVis_IOUNotExpired_p = true,
                                        wIOUNotExpired_p = _FYiou.Where(q => q.wExpriedDay >= 0 && q.wIOUType == "FIOU").Select(s => s.wOutstanding).Sum(),

                                        wIOUExpired = _FYiouline.Where(q => q.wExpriedDay < 0 && q.wIOUType == "FIOU").Select(s => s.wOutstanding).Sum(),
                                        wVis_IOUExpired_p = true,
                                        wIOUExpired_p = _FYiou.Where(q => q.wExpriedDay < 0 && q.wIOUType == "FIOU").Select(s => s.wOutstanding).Sum(),

                                        wIOU = _FYiouline.Where(q => q.wIOUType == "FIOU").Select(s => s.wOutstanding).Sum(),
                                        wVis_IOU_p = true,
                                        wIOU_p = _FYiou.Where(q => q.wIOUType == "FIOU").Select(s => s.wOutstanding).Sum(),

                                        wIOUNotExpired_loan = _FYiouline_loan.Where(q => q.wExpriedDay >= 0 && q.wIOUType == "FIOU").Select(s => s.wOutstanding).Sum(),
                                        wVis_IOUNotExpired_loan_p = true,
                                        wIOUNotExpired_loan_p = _FYiou_loan.Where(q => q.wExpriedDay >= 0 && q.wIOUType == "FIOU").Select(s => s.wOutstanding).Sum(),

                                        wIOUExpired_loan = _FYiouline_loan.Where(q => q.wExpriedDay < 0 && q.wIOUType == "FIOU").Select(s => s.wOutstanding).Sum(),
                                        wVis_IOUExpired_loan_p = true,
                                        wIOUExpired_loan_p = _FYiou_loan.Where(q => q.wExpriedDay < 0 && q.wIOUType == "FIOU").Select(s => s.wOutstanding).Sum(),

                                        wIOU_loan = _FYiouline_loan.Where(q => q.wIOUType == "FIOU").Select(s => s.wOutstanding).Sum(),
                                        wVis_IOU_loan_p = true,
                                        wIOU_loan_p = _FYiou_loan.Where(q => q.wIOUType == "FIOU").Select(s => s.wOutstanding).Sum(),

                                        wIOU_Store = _FYiouline_Store.Where(q => q.wIOUType == "FIOU").Select(s => s.wOutstanding).Sum() * -1,
                                        wVis_IOU_Store_p = true,
                                        wIOU_Store_p = _FHiou_Store.Where(q => q.wIOUType == "FIOU").Select(s => s.wOutstanding).Sum() * -1,

                                        wIOU_NSettle = _FYiouline_NSettle.Where(q => q.wIOUType == "FIOU").Select(s => s.wOutstanding).Sum(),
                                        wVis_IOU_NSettle_p = true,
                                        wIOU_NSettle_p = _FYiou_NSettle.Where(q => q.wIOUType == "FIOU").Select(s => s.wOutstanding).Sum(),

                                        wBalance = _Credit_data.wCreditAmtForeign - _FYiouline.Where(q => q.wIOUType == "FIOU").Select(s => s.wOutstanding).Sum()
                                    });
                                    break;

                                #endregion 海外

                                #region 營運

                                case "OPERATE":
                                    AgentSummaryCreditInfoDataList.Add(new AgentSummaryCreditInfoModel() {
                                        wTypeCode = InfoType,
                                        wType = Lang.global_txtOperate,

                                        wAmount = _Credit_data.wCreditAmtYellow,

                                        wIOUNotExpired = _FYiouline.Where(q => q.wExpriedDay >= 0 && q.wIOUType == "YIOU").Select(s => s.wOutstanding).Sum(),
                                        wVis_IOUNotExpired_p = true,
                                        wIOUNotExpired_p = _FYiou.Where(q => q.wExpriedDay >= 0 && q.wIOUType == "YIOU").Select(s => s.wOutstanding).Sum(),

                                        wIOUExpired = _FYiouline.Where(q => q.wExpriedDay < 0 && q.wIOUType == "YIOU").Select(s => s.wOutstanding).Sum(),
                                        wVis_IOUExpired_p = true,
                                        wIOUExpired_p = _FYiou.Where(q => q.wExpriedDay < 0 && q.wIOUType == "YIOU").Select(s => s.wOutstanding).Sum(),

                                        wIOU = _FYiouline.Where(q => q.wIOUType == "YIOU").Select(s => s.wOutstanding).Sum(),
                                        wVis_IOU_p = true,
                                        wIOU_p = _FYiou.Where(q => q.wIOUType == "YIOU").Select(s => s.wOutstanding).Sum(),

                                        wIOUNotExpired_loan = _FYiouline_loan.Where(q => q.wExpriedDay >= 0 && q.wIOUType == "YIOU").Select(s => s.wOutstanding).Sum(),
                                        wVis_IOUNotExpired_loan_p = true,
                                        wIOUNotExpired_loan_p = _FYiou_loan.Where(q => q.wExpriedDay >= 0 && q.wIOUType == "YIOU").Select(s => s.wOutstanding).Sum(),

                                        wIOUExpired_loan = _FYiouline_loan.Where(q => q.wExpriedDay < 0 && q.wIOUType == "YIOU").Select(s => s.wOutstanding).Sum(),
                                        wVis_IOUExpired_loan_p = true,
                                        wIOUExpired_loan_p = _FYiou_loan.Where(q => q.wExpriedDay < 0 && q.wIOUType == "YIOU").Select(s => s.wOutstanding).Sum(),

                                        wIOU_loan = _FYiouline_loan.Where(q => q.wIOUType == "YIOU").Select(s => s.wOutstanding).Sum(),
                                        wVis_IOU_loan_p = true,
                                        wIOU_loan_p = _FYiou_loan.Where(q => q.wIOUType == "YIOU").Select(s => s.wOutstanding).Sum(),

                                        wIOU_Store = _FYiouline_Store.Where(q => q.wIOUType == "YIOU").Select(s => s.wOutstanding).Sum() * -1,
                                        wVis_IOU_Store_p = true,
                                        wIOU_Store_p = _FHiou_Store.Where(q => q.wIOUType == "YIOU").Select(s => s.wOutstanding).Sum() * -1,

                                        wIOU_NSettle = _FYiouline_NSettle.Where(q => q.wIOUType == "YIOU").Select(s => s.wOutstanding).Sum(),
                                        wVis_IOU_NSettle_p = true,
                                        wIOU_NSettle_p = _FYiou_NSettle.Where(q => q.wIOUType == "YIOU").Select(s => s.wOutstanding).Sum(),

                                        wBalance = _Credit_data.wCreditAmtYellow - _FYiouline.Where(q => q.wIOUType == "YIOU").Select(s => s.wOutstanding).Sum()
                                    });
                                    break;

                                    #endregion 營運
                            }
                        }
                    }

                    Raise_CreditInfo();
                } else {
                    AgentSummaryCreditInfoDataList = null;
                }
            } catch (Exception) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            } finally {
                IsCreditStatusBusy = false;
            }
        }

        //private async void Load_AgentSummary_CreditInfo_V2() {
        //    IsCreditStatus_V2Busy = true;
        //    try {
        //        string _wAgentCodeIn = AgentSummaryData.wAgentCodeIn;

        //        Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt _pRt = new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt()
        //        { pAgentCodeIn = _wAgentCodeIn, pIsUpAgent = 'Y', pCreditType = CreditStatusItemV2.First() };

        //        Base.BaseService.GetAgentSummaryCredit_UpLvl_V2Rp _u = await GetAgentSummaryCredit_UpLvl_V2Async(_pRt);

        //        AgentSummaryCredit_Summary_UpLv_V2 = new ObservableCollection<Base.BaseService.GetAgentSummaryCredit_UpLvl_V2Result>(_u.wLst);

        //        AgentSummaryCredit_Summary_UpLv_V2.Where(x => x.wAgentCodeIn.Equals(_wAgentCodeIn)).FirstOrDefault(x => x.wShowRemarkBtn = false);

        //    } catch (Exception) {
        //        AgentSummaryCredit_Summary_UpLv_V2 = null;

        //        ShowMessage(DialogType.Error, Lang.global_msgError);
        //    } finally {
        //        IsCreditStatus_V2Busy = false;
        //    }
        //}

        private async void Load_AgentSummary_CreditInfo_V3(string pCurrency = "HKD") {
            IsCreditStatus_V2Busy = true;
            try {
                string _wAgentCodeIn = AgentSummaryData.wAgentCodeIn;

                Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Rt _pRt = new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Rt() { pAgentCodeIn = _wAgentCodeIn, pIsUpAgent = 'Y', pCreditType = CreditStatusItemV3.First(), pCurrCode = pCurrency };

                Base.BaseService.GetAgentSummaryCredit_UpLvl_V3Rp _u = await GetAgentSummaryCredit_UpLvl_V3Async(_pRt);

                AgentSummaryCredit_Summary_UpLv_V3 = new ObservableCollection<Base.BaseService.GetAgentSummaryCredit_UpLvl_V3Result>(_u.wLst);

                AgentSummaryCredit_Summary_UpLv_V3.Where(x => x.wAgentCodeIn.Equals(_wAgentCodeIn)).FirstOrDefault(x => x.wShowRemarkBtn = false);

            } catch (Exception) {
                AgentSummaryCredit_Summary_UpLv_V3 = null;

                ShowMessage(DialogType.Error, Lang.global_msgError);
            } finally {
                IsCreditStatus_V2Busy = false;
            }
        }


        private async void LoadDLAgentExpCredit() {
            GetDLAgentExpCreditRt _rt = new AgentService.GetDLAgentExpCreditRt() {
                pAgentCodeIn = AgentCodeIn
            };
            GetDLAgentExpCreditRp _u = await __repository.GetDLAgentExpCredit(_rt);
            if (_u.msg == "OK") {
                btnDLAgentExpCredit = Lang.wDLAgentExpCredit + "(" + _u.wLst.Count() + ")";
            }
        }

        private async void LoadAgentExpCredit() {
            GetAgentExpCreditRt _rt = new GetAgentExpCreditRt() {
                pUpLvlAgentCodeIn = "",
                pAgentCodeIn = AgentCodeIn,
                pLineGrp = LoginInfo.wLineGrp
            };
            GetAgentExpCreditRp _u = await __repository.GetAgentExpCredit(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount == 1) {
                    AgentgentExpCreditData = _u.wLst.FirstOrDefault();
                    if (AgentgentExpCreditData.wExpCreditAmt == -999) {
                        IsShowExpUnlimitedCredit = true;
                        IsShowUpLvlExpCreditAmt = false;
                    } else {
                        IsShowExpUnlimitedCredit = false;
                        IsShowUpLvlExpCreditAmt = true;
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }
        //2019-10-17 OP#34202 [新會籍] 消費信用額 Add 消費信用總額 
        private async void LoadAgentPointExpCredit() {
            GetAgentPointExpCreditRt _rt = new GetAgentPointExpCreditRt() {
                pAgentCodeIn = AgentCodeIn
            };
            GetAgentPointExpCreditRp _u = await __repository.GetAgentPointExpCredit(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    AgentPointExpCreditData = _u.wLst.FirstOrDefault();
                    ExpCreditTotalAmt = (AgentPointExpCreditData.ExpCreditTotalAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT) + " HKD";
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }

        private void LoadPointsStatus() {
            UcCreditDescVM.AgentCodeIn = AgentCodeIn;
            UcCreditDescVM.OnSearchData();
        }

        //AgentSummary_CompAll 集團概況
        private async void Load_AgentSummary_CompAll() {
            try {
                IsCompAllStatusBusy = true;
                UcCompAllStatusVM.wLocation = "";
                GetAgentSummary_AmountByCurrCodeRt _compAllRt = new GetAgentSummary_AmountByCurrCodeRt() {
                    pAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                    pYear = UcTopDateVM.wYear,
                    pMonth = UcTopDateVM.wMonth,
                    pCardCodeIn = "",
                    pShowCommDrink = "N",
                    //pLocation = "", --2015年7月28日09:26:53
                    pLocation = UcCompAllStatusVM.SelectedLocation == null ? "" : UcCompAllStatusVM.SelectedLocation.wLocation,
                    //pCompNo = LoginInfo.wCompNo --2015年7月28日09:28:54
                    pCompNo = UcCompAllStatusVM.SelectedCompany == null ? 0 : UcCompAllStatusVM.SelectedCompany.wCompNo,
                    pCageCodeIn = UcCompAllStatusVM.SelectedCompany == null ? "" : UcCompAllStatusVM.SelectedCompany.wCageCodeIn,
                    pWithHiddenPlay = wIsHiddenPlay_CA


                };
                GetAgentSummary_AmountByCurrCodeRp _compAllRp = await __repository.GetAgentSummary_AmountByCurrCodeAsync(_compAllRt);
                if (_compAllRp.msg == "OK") {
                    AgentSummaryCompAll_Summary = new ObservableCollection<GetAgentSummary_AmountByCurrCodeResult>(_compAllRp.wLst);
                    AgentSummaryCompAll_Penalty = new ObservableCollection<GetAgentSummary_AmountByCurrCodeResult>(_compAllRp.wLst.Where(c => c.wIOUPenalty > 0 && !string.IsNullOrEmpty(c.wCurrCode)));
                    if (AgentSummaryCompAll_Penalty == null || AgentSummaryCompAll_Penalty.Count() == 0) {
                        AgentSummaryCompAll_Penalty = new ObservableCollection<GetAgentSummary_AmountByCurrCodeResult>(_compAllRp.wLst.Where(c => c.wCurrCode == "HKD"));
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _compAllRp.msg);
                }
            } catch (Exception _ex) {
                IsCompAllStatusBusy = false;
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            } finally {
                IsCompAllStatusBusy = false;
            }
        }

        //AgentSummary_CompAll 集團概況 for Popup
        private async void Load_AgentSummary_CompAllInfo() {
        }

        private void Call_FinancialCentre() {
            CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                bAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                pDisplayType = FinancialDisplayType.ALL
            }, true, ActionType.NONE, false);
        }

        private void Call_FinancialCentre_Inactive() {
            CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView_Inactive", "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                bAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                pDisplayType = FinancialDisplayType.ALL
            }, true, ActionType.NONE, false);
        }

        private void Call_GroupMarkerInfo() {
            CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.GroupMarkerInfoView", "GROUP_MARKER_INFO", new ModelBase {
                bFlowCd = "GroupMarker",
                bAgentCodeIn = AgentSummaryData.wAgentCodeIn
            }, true, ActionType.NONE, false);
        }

        private void OnDialCommand(object pRecord) {
            GetAgentSummary_AgentAuthResult AgentAuthResult = (GetAgentSummary_AgentAuthResult)pRecord;
            if (AgentAuthResult.wAuthIdentity == "MDBOSS") {
                ShowMessage(DialogType.Error, Lang.msgErrFail + "\r\n" + Lang.txtMDBoss);
            } else {
                bool rtnResult = false;

                if (SysInfo.IsTelB) {
                    rtnResult = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVR_TelBView), "ChnageIVRPWD", new RollsMary.Base.Model.ActionByModel() {
                        IVRType = IVRType.CALL_AGENT,
                        pAgentCodeIn = AgentAuthResult.wAgentCodeIn,
                        pUpLvlAgentCodeIn = AgentAuthResult.wUpLvlAgentCodeIn,
                        pType = AgentAuthResult.wType
                    });
                } else {
                    rtnResult = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVRView), "ChnageIVRPWD", new RollsMary.Base.Model.ActionByModel() {
                        IVRType = IVRType.CALL_AGENT,
                        pAgentCodeIn = AgentAuthResult.wAgentCodeIn,
                        pUpLvlAgentCodeIn = AgentAuthResult.wUpLvlAgentCodeIn,
                        pType = AgentAuthResult.wType
                    });
                }


                if (rtnResult)
                    base.Run_CloseCommand(PopupResultType.Success);
            }
        }

        public async void AgentAuth_SelectionChanged(GetAgentSummary_AgentAuthResult obj) {
            if (obj != null) {
                IsBusy = true;
                UcAgentPhotoVM.wRefRID = obj.RowID;
                UcAgentIDVM.wRefRID = obj.RowID;
                UcAgentPassportVM.wRefRID = obj.RowID;
                UcAgentApplicationVM.wRefRID = obj.RowID;
                UcAgentSignatureVM.wRefRID = obj.RowID;
                UcPhotoVM = UcAgentIDVM;
                IsBusy = false;
            }
        }

        public async void OnAgent_SelectionChanged() {
            IsBusy = true;
            UcAgentPhotoVM.wRefRID = AgentSummaryData.RowID;
            UcAgentIDVM.wRefRID = AgentSummaryData.RowID;
            UcAgentPassportVM.wRefRID = AgentSummaryData.RowID;
            UcAgentApplicationVM.wRefRID = AgentSummaryData.RowID;
            UcAgentSignatureVM.wRefRID = AgentSummaryData.RowID;
            UcPhotoVM = UcAgentIDVM;
            IsBusy = false;
        }



        private void EditAuthData(object pRecord) {
            var obj = (GetAgentSummary_AgentAuthResult)pRecord;
            string _helpKey = "EditAgent";
            if (obj.wType == "STORE") {
                _helpKey = "EditStore";
            }
            if (obj.wAuthIdentity == "MDBOSS") {
                Check_ActionCodeProcess(ActionType.UPDATE.ToString(), new EditAgentMessage() {
                    RowId = obj.RowID,
                    pActionType = 'U',
                    bActionType = ActionType.UPDATE,
                    Key = _helpKey,
                    bData = "MDEDIT_Auth",
                    UpLvlAgentCodeIn = obj.wUpLvlAgentCodeIn
                }, ViewModelCode.AGENT_SUMMARY);
            } else {
                Check_ActionCodeProcess(ActionType.EDIT.ToString(), new EditAgentMessage() {
                    RowId = obj.RowID,
                    pActionType = 'U',
                    bActionType = ActionType.UPDATE,
                    Key = _helpKey,
                    bData = "EDIT_Auth",
                    UpLvlAgentCodeIn = obj.wUpLvlAgentCodeIn
                }, ViewModelCode.AGENTDTL);
            }
        }

        private void EditRemarkHisData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new Base.Model.EditAgentRemarkHisMessage() {
                RowId = ((GetAgentRemarkHisForAgentSummayResult)pRecord).RowID,
                pActionType = 'U',
                bActionType = ActionType.EDIT
            }, ViewModelCode.AGENTREMARKHISLST);
        }

        private async void TranslateData(object pRecord) {
            if (pRecord != null && pRecord is GetAgentRemarkHisForAgentSummayResult) {
                GetAgentRemarkHisForAgentSummayResult _model = (GetAgentRemarkHisForAgentSummayResult)pRecord;
                _model.wIsShowTranslate = !_model.wIsShowTranslate;
                if (_model.wIsShowTranslate) {
                    if (string.IsNullOrEmpty(_model.wTranslateRemark) && !string.IsNullOrEmpty(_model.wRemark)) {//翻譯過就不需要重新翻譯了
                        try {
                            IsAgentRemarkBusy = true;
                            SetApiGoogleTranslateRt _rt = new SetApiGoogleTranslateRt() { pSourceStr = _model.wRemark, pTargeLang = GoogleTranslateLang.English };
                            SetApiGoogleTranslateRp _rp = await __repository.SetApiGoogleTranslate(_rt);
                            if (_rp.msg == "OK") {
                                _model.wTranslateRemark = _rp.wTargetStr;
                            } else {
                                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                            }
                        } catch (Exception _ex) {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
                        } finally {
                            IsAgentRemarkBusy = false;
                        }
                    }
                }

            }

        }

        private void OnRemarkHisListCommand() {
            CreatePage(typeof(AgentRemarkHisLstView).Module.Name, typeof(AgentRemarkHisLstView).FullName, "AGENTREMARKHISLST", new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn }, ActionType.SEARCH);
        }

        private void OnRemarkHisSelectedChangedData() {
            Load_AgentRemark();
        }

        private void OnDownLoadAgentDocCommand(GetDocumentByRefRidResult param) {
            //DownLoadAgentDoc(param);
            if (param.wType != "OTHER")
                Check_ActionCodeProcess("EXPORT", new ModelBase() { bData = param }, ViewModelCode.UCPHOTOENLARGE);
            else
                Check_ActionCodeProcess("EXPORT", new ModelBase() { bData = param }, ViewModelCode.POPUPUPLOADFILE);
        }

        private void OnDownLoadAgentRelatedDocCommand(GetAgentContractLstResult param) {
            Check_ActionCodeProcess("EXPORT", new ModelBase() { bData = param }, ViewModelCode.POPUPCRMUPLOADFILE);
        }

        private void OnSearchAgentCardCommand() {
            Load_AgentCard();
        }

        private void OnSearchSunPosExpCommand() {
            Load_SunPosExp();
        }

        private void OnAddNewAgentRemarkHisCommand() {
            try {
                if ((!string.IsNullOrEmpty(AgentSummaryData.wAgentCodeIn)) || AgentSummaryData.wAgentCodeIn != ".") {
                    Check_ActionCodeProcess("INSERT", new Base.Model.EditAgentRemarkHisMessage() { RowId = -1, pActionType = 'I', bActionType = ActionType.INSERT, AgentCodeIn = AgentSummaryData.wAgentCodeIn }, ViewModelCode.AGENTREMARKHISLST);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnAddNewAgentDocCommand() {
            try {
                if ((!string.IsNullOrEmpty(AgentSummaryData.wAgentCodeIn)) || AgentSummaryData.wAgentCodeIn != ".") {
                    Check_ActionCodeProcess("UPDATE", new UploadFileModel() {
                        wRefRID = AgentSummaryData.wAgentCodeIn.ToString(),
                        wCategory = FileCategory.AGENT.ToString(),
                        wRefTable = "mAgent",
                        pShowType = FileType.ID | FileType.APPLICATION | FileType.PASSPORT | FileType.PHOTO | FileType.SIGNATURE | FileType.OTHER,
                        wType = FilterDocFileType,
                        bActionType = ActionType.INSERT
                    }, ViewModelCode.POPUPUPLOADFILE);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnAddNewAgentRelatedDocCommand() {
            try {
                if ((!string.IsNullOrEmpty(AgentSummaryData.wAgentCodeIn)) || AgentSummaryData.wAgentCodeIn != ".") {
                    Check_ActionCodeProcess("UPDATE", new CRMUploadFileModel() {
                        wRefRID = AgentSummaryData.wAgentCodeIn.ToString(),
                        wCategory = FileCategory.AGENT.ToString(),
                        wRefTable = "mAgent",
                        pShowType = OrgRelatedFileTypeList,
                        wType = FilterRelatedDocFileType,
                        bActionType = ActionType.INSERT
                    }, ViewModelCode.POPUPCRMUPLOADFILE);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }
        private void OnDeleteAgentDocCommand(GetDocumentByRefRidResult doc) {
            if (doc.wType != "OTHER")
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = doc }, ViewModelCode.UCPHOTOENLARGE);
            else

                Check_ActionCodeProcess("DELETE", new UploadFileModel() {
                    RowID = doc.RowID,
                    wRefRID = AgentSummaryData.wAgentCodeIn.ToString(),
                    wCategory = FileCategory.AGENT.ToString(),
                    wRefTable = "mAgent",
                    bActionType = ActionType.DELETE,
                    bData = doc
                }, ViewModelCode.POPUPUPLOADFILE);
        }
        private void OnDeleteAgentRelatedDocCommand(GetAgentContractLstResult doc) {
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = doc }, ViewModelCode.POPUPCRMUPLOADFILE);
        }

        private void OnEditAgentRelatedDocCommand(GetAgentContractLstResult doc) {
            Check_ActionCodeProcess("EDIT", new CRMUploadFileModel() {
                wAccompaniedBy = doc.wAccompaniedBy,
                wRefRID = doc.wAgentCodeIn,
                wDesc = doc.wDesc,
                wCategory = doc.wCategory,
                RowID = doc.RowID,
                wStatus = doc.wStatus,
                wType = doc.wType,
                wCompleteDt = doc.wCompleteDt,
                wRefTable = doc.wRefTable,
                wDocumentRid = doc.wDocumentRid,
                wFileName = doc.wDocName,
                wFileExt = doc.wDocExt,
                wByteFile = doc.wFileData.ToArray(),
                pShowType = OrgRelatedFileTypeList,
                bActionType = ActionType.EDIT
            }, ViewModelCode.POPUPCRMUPLOADFILE);
        }

        private async void DeleteAgentDoc(object bData) {
            var obj = bData as GetDocumentByRefRidResult;
            var rp = await __repository.SetDocumentAsync(new SetDocument_AgentRt() {
                pDocumentModel = new GetDocumentResult[] { new GetDocumentResult() { RowID = obj.RowID, wStatus = obj.wStatus } },
                bActionType = 'D',
                bMainCompNo = LoginInfo.wCompMainNo
            });
            if (rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                IsAgentDocChangePhoto = true;
                IsAgentDocChangePassport = true;
                IsAgentDocChangeID = true;
                IsAgentDocChangeApplicaion = true;
                IsAgentDocChangeSignature = true;
                Load_AgentDoc();
                UcAgentPhotoVM.wRefRID = AgentSummaryData.RowID;
                UcAgentIDVM.wRefRID = AgentSummaryData.RowID;
                UcAgentPassportVM.wRefRID = AgentSummaryData.RowID;
                UcAgentApplicationVM.wRefRID = AgentSummaryData.RowID;
                UcAgentSignatureVM.wRefRID = AgentSummaryData.RowID;
            } else {
                ShowMessage(DialogType.Error, rp.msg);
            }
        }

        private async void DeleteAgentRelatedDoc(object bData) {
            var obj = bData as GetAgentContractLstResult;
            var rp = await __repository.SetDocumentWithAgentContractAsync(new SetDocumentWithAgentContractRt() {
                pDocumentModel = new GetDocumentResult[] { new GetDocumentResult() {
                    RowID = obj.wDocumentRid,
                    wStatus = obj.wStatus,
                    wRefRID = obj.wRefRID,
                    wUpdBy = base.UpdateUserRid,
                    wUpdDt = DateTime.UtcNow.AddHours(8) } },
                bActionType = 'D',
                pAgentContractModel = new GetAgentContractResult[] { new GetAgentContractResult() {
                    RowID = obj.RowID,
                    wStatus = obj.wStatus,
                    wDocumentRid = obj.wDocumentRid,
                    wUpdBy = (long)base.UpdateUserRid,
                    wUpdDt = DateTime.UtcNow.AddHours(8) } },
                bMainCompNo = LoginInfo.wCompMainNo
            });
            if (rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                IsAgentDocChangePhoto = true;
                IsAgentDocChangePassport = true;
                IsAgentDocChangeID = true;
                IsAgentDocChangeApplicaion = true;
                IsAgentDocChangeSignature = true;
                Load_AgentRelatedDoc();
            } else {
                ShowMessage(DialogType.Error, rp.msg);
            }
        }
        private void DownLoadAgentDoc(object bData) {
            var obj = bData as GetDocumentByRefRidResult;
            if (obj != null && obj.wFileData != null && obj.wFileData.ToArray().Length > 0) {
                var dialog = new SaveFileDialog {
                    FileName = obj.wDocName,
                    DefaultExt = "." + obj.wDocExt,
                    Filter = string.Format("{0}|*.{0}|{1} (*.*)|*.*", obj.wDocExt, Lang.txtAllFiles),
                    FilterIndex = 1
                };
                if (dialog.ShowDialog() ?? false) {
                    try {
                        MemoryStream _ms = new MemoryStream();
                        var _imgExtLst = new List<string> { "jpg", "jpeg", "gif", "png" };

                        if (_imgExtLst.Contains(Convert.ToString(obj.wDocExt).ToLower())) {
                            BitmapSource bitmap = (BitmapSource)new ImageSourceConverter().ConvertFrom(obj.wFileData.ToArray());

                            _ms = new MemoryStream();
                            JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                            encoder.Frames.Add(BitmapFrame.Create(Utils.AddWatermark(bitmap, LoginInfo.wUserId, null)));
                            encoder.Save(_ms);
                        } else {
                            _ms = new MemoryStream(obj.wFileData.ToArray());

                        }

                        using (var stream = dialog.OpenFile()) {
                            var writer = new BinaryWriter(stream);
                            writer.Write(_ms.ToArray());
                        }

                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + ex.Message);
                    }
                }
            }
        }

        private void DownLoadAgentRelatedDoc(object bData) {
            var obj = bData as GetAgentContractLstResult;
            if (obj != null && obj.wFileData != null && obj.wFileData.ToArray().Length > 0) {
                var dialog = new SaveFileDialog {
                    FileName = obj.wDocName,
                    DefaultExt = "." + obj.wDocExt,
                    Filter = string.Format("{0}|*.{0}|{1} (*.*)|*.*", obj.wDocExt, Lang.txtAllFiles),
                    FilterIndex = 1
                };
                if (dialog.ShowDialog() ?? false) {
                    try {
                        MemoryStream _ms = new MemoryStream();
                        var _imgExtLst = new List<string> { "jpg", "jpeg", "gif", "png" };

                        if (_imgExtLst.Contains(obj.wDocExt.ToLower())) {
                            BitmapSource bitmap = (BitmapSource)new ImageSourceConverter().ConvertFrom(obj.wFileData.ToArray());

                            _ms = new MemoryStream();
                            JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                            encoder.Frames.Add(BitmapFrame.Create(Utils.AddWatermark(bitmap, LoginInfo.wUserId, null)));
                            encoder.Save(_ms);
                        } else {
                            _ms = new MemoryStream(obj.wFileData.ToArray());

                        }

                        using (var stream = dialog.OpenFile()) {
                            var writer = new BinaryWriter(stream);
                            writer.Write(_ms.ToArray());
                        }
                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + ex.Message);
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                }
            }
        }

        //將類型不是在列表的轉為其他(OTHER)
        private void ChangNotInFileTypeLstToOther(List<GetDocumentByRefRidResult> pList) {
            foreach (GetDocumentByRefRidResult item in pList) {
                int _count = FileTypeLst.Options.Where(s => s.Key == item.wType).Count();
                if (_count == 0) {
                    item.wType = FileType.OTHER.ToString();
                }
            }
        }

        private void OnAuthCommand() {
            SearchStr = "CheckIVR";
            Check_ActionCodeProcess(ActionType.UPDATE.ToString(), new ModelBase() {

                bActionType = ActionType.UPDATE,
                bData = "CheckIVR"

            }, ViewModelCode.AGENT_SUMMARY);
            SearchStr = "";
        }



        private void OnShowIVRStatusCommand() {
            //IsActivated = !IsActivated;

            SearchStr = "Check IVR Status";
            Check_ActionCodeProcess(ActionType.UPDATE.ToString(), new ModelBase() {

                bActionType = ActionType.UPDATE,
                bData = "IVRStatus"

            }, ViewModelCode.AGENT_SUMMARY);
            SearchStr = "";
        }


        private void OnEditAgentCommand() {
            var _data = AgentSummaryData;
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new EditAgentMessage() {
                RowId = _data.RowID,
                pActionType = 'U',
                bActionType = ActionType.EDIT
            }, ViewModelCode.AGENTDTL);
        }

        private void OnEditAgentExtCommand() {
            Check_ActionCodeProcess("VIEW", null, ViewModelCode.AGENTEXT);
        }

        //OP#17327 修改戶口記錄里的會籍部搬到查數易 20180320
        private void OnEditAgentExtMembershipCommand() {
            Check_ActionCodeProcess("VIEW", null, ViewModelCode.AGENTEXTMEMBERSHIPDTL);
        }

        private void OnEditAccountTypeCommand() {
            Check_ActionCodeProcess("VIEW", null, ViewModelCode.POPUPAGENTACCOUNTTYPEDTL);
        }

        private void OnEditAgentIDCommand() {
            CreatePopup(typeof(AgentIdentityLstView), "", new ModelBase() {
                bAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                bData = AgentSummaryData,
                bFunctionCd = ViewModelCode.AGENTIDENTITYLST,
            }, true, ActionType.EDIT);
        }

        private void OnNewUnderAgentCommand() {
            var _data = AgentSummaryData;
            Check_ActionCodeProcess(ActionType.INSERT.ToString(), new EditAgentMessage() {
                RowId = _data.RowID,
                pActionType = 'I',
                bActionType = ActionType.INSERT,
                Key = "NewUnderAgent",
                Agent = new GetAgent_ByKeyResult() {
                    RowID = _data.RowID,
                    wAgentCode = _data.wAgentCode,
                    wGroupNo = _data.wGroupNo,
                    wAgentCodeIn = _data.wAgentCodeIn,
                    wCName = _data.wCName,
                    wAgentLevel = _data.wAgentLevel,
                    //wIsShareGrp = _data.wIsShareGrp,
                    //wShareLevel = _data.wShareLevel,
                    wShareGrp = _data.wShareGrp,
                    wLineGrp = _data.wLineGrp
                }
            }, ViewModelCode.AGENTLST);
        }

        private void OnNewAuthorizeCommand() {
            if (AgentSummaryData.wStatus == 'A') {
                var _data = AgentSummaryData;
                Check_ActionCodeProcess(ActionType.INSERT.ToString(), new EditAgentMessage() {
                    RowId = _data.RowID,
                    pActionType = 'I',
                    bActionType = ActionType.INSERT,
                    Key = "NewAuthorize",
                    Agent = new GetAgent_ByKeyResult() {
                        RowID = _data.RowID,
                        wAgentCode = _data.wAgentCode,
                        wGroupNo = _data.wGroupNo,
                        wAgentNo = _data.wAgentNo,
                        wAgentCode_Src = _data.wAgentCode_Src,
                        wAgentCode_Old = _data.wAgentCode_Old,
                        wAgentCode_Display = _data.wAgentCode_Display,
                        wAgentCodeIn = _data.wAgentCodeIn,
                        wCName = _data.wCName,
                        wAgentLevel = _data.wAgentLevel,
                        wShareGrp = _data.wShareGrp,
                        wLineGrp = _data.wLineGrp
                    }
                }, ViewModelCode.AGENTLST);

            } else {
                ShowMessage(DialogType.Warning, "戶口不活躍不能新增授權人");
            }
        }

        private void OnAddNewIOUCommand() {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2", "") == "Y") {
                CreatePage("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlV2View", ViewModelCode.MARKERDTLV2, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.MARKERDTLV2 }, ActionType.INSERT);
            } else {
                CreatePage("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlView", ViewModelCode.MARKERDTL, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.MARKERDTL }, ActionType.INSERT);
            }
        }

        private void OnSettleTranCommand() {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_INSTANT_V2", "") == "Y") {
                CreatePage("RollsMary.Settlement.dll", "RollsMary.Settlement.View.SettleInstantV2View", ViewModelCode.SETTLEINSTANTV2, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn, bData = UcTopDateVM.wYearMth }, ActionType.EDIT);
            } else {
                CreatePage("RollsMary.Settlement.dll", "RollsMary.Settlement.View.SettleInstantView", ViewModelCode.SETTLEINSTANT, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn, bData = UcTopDateVM.wYearMth }, ActionType.EDIT);
            }
        }

        private void OnSettleTran_V3Command() {
            CreatePage("RollsMary.Settlement.dll", "RollsMary.Settlement.View.SettleInstantV3View", ViewModelCode.SETTLEINSTANT, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn, bData = UcTopDateVM.wYearMth }, ActionType.EDIT);
        }

        private void OnCreateLIMOBookingCommand() {
            CreatePopup("RollsMary.Others.dll", "RollsMary.Others.View.LIMOBookingView", "", new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn }, true, ActionType.NONE);
        }

        private void OnAddNewExpCommand() {
            CreatePage("RollsMary.Expense.dll", "RollsMary.Expense.View.ExpTranLstView", ViewModelCode.EXPTRANLST, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn }, ActionType.INSERT);
        }

        private void OnEditCreditCommand() {
            CreatePage("RollsMary.Marker.dll", "RollsMary.Marker.View.CreditDtlView", ViewModelCode.CREDITDTL, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn, bFunctionCd = ViewModelCode.AGENT_SUMMARY }, ActionType.EDIT);
        }

        private void OnLatestSalaryCommand() {
            CreatePage("RollsMary.Settlement.dll", "RollsMary.Settlement.View.SettleTranComplexLstView", ViewModelCode.SETTLETRANCOMPLEXLST, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn, bData = UcTopDateVM.wYearMth }, ActionType.EDIT);
        }

        private void OnNew2ndShareHolderGroupCommand() {
            var _data = AgentSummaryData;
            Check_ActionCodeProcess(ActionType.INSERT.ToString(), new EditAgentMessage() {
                RowId = _data.RowID,
                pActionType = 'I',
                bActionType = ActionType.INSERT,
                Key = "New2ndShareHolderGroup",
                Agent = new GetAgent_ByKeyResult() {
                    RowID = _data.RowID,
                    wAgentCode = _data.wAgentCode,
                    wGroupNo = _data.wGroupNo,
                    wAgentCodeIn = _data.wAgentCodeIn,
                    wCName = _data.wCName,
                    wAgentLevel = _data.wAgentLevel,
                    //wIsShareGrp = _data.wIsShareGrp,
                    //wShareLevel = _data.wShareLevel,
                    wShareGrp = _data.wShareGrp,
                    wLineGrp = _data.wLineGrp
                }
            }, ViewModelCode.AGENTLST);
        }

        private void OnStoreCTransferToCommand() {
            CreatePopup(
                typeof(Agent.View.Popup.PopupStoreCTransferToView), "",
                new ModelBase() { bData = AgentSummaryData },
                true,
                ActionType.NONE);
        }

        private void OnChipTranConvertCommand() {
            CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.ChipTranConvertView", "CHIPTRANCONVERTVIEW_RTN", new FinancialCentreModel {
                bAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                pDisplayType = FinancialDisplayType.ALL
            }, true, ActionType.NONE, false);
        }

        private void OnChipTranDiscountChipExchangeCommand() {
            CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.ChipTranDiscountChipExchangeView", "CHIPTRANDISCOUNTCHIPVIEW_RTN", new ModelBase {
                bAgentCodeIn = AgentSummaryData.wAgentCodeIn
            }, true, ActionType.NONE, false);
        }


        private void OnChipTranCurrExchangeCommand() {
            CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.ChipTranCurrExchangeView", "CHIPTRANCURREXCHANGEVIEW_RTN", new FinancialCentreModel {
                bAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                pDisplayType = FinancialDisplayType.ALL
            }, true, ActionType.NONE, false);
        }

        private void OnShowIOURejectLogCommand() {
            CreatePopup(typeof(View.Popup.PopUpIOURejectLogView), "", new ModelBase { bAgentCodeIn = this.AgentSummaryData.wAgentCodeIn }, true);

        }

        private void OnUnlockAgentIVRLockCommand() {
            Check_ActionCodeProcess(ActionType.UPDATE.ToString(), new ModelBase() {
                bAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                bData = AgentSummaryData,
                bType = "IVR_LOCK",
                bFunctionCd = ViewModelCode.AGENTACCOUNTLOCK,
            }, UNLOCK_IVR);


        }

        private void OnUnlockAgentAccLockCommand() {
            Check_ActionCodeProcess(ActionType.UPDATE.ToString(), new ModelBase() {
                bAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                bData = AgentSummaryData,
                bType = "ACCOUNT_LOCK",
                bFunctionCd = ViewModelCode.AGENTACCOUNTLOCK,
            }, UNLOCK_ACCOUNT);
        }



        private void OnNextAgentPhotoCommand() {
            if (__curAgentPhotoIndex + 1 == UcPhotoVMLst.Count)
                __curAgentPhotoIndex = 0;
            else
                __curAgentPhotoIndex++;
            UcPhotoVM = UcPhotoVMLst[__curAgentPhotoIndex];
            RaisePropertyChanged("wNumOfPhoto");
        }

        private void OnPreAgentPhotoCommand() {
            if (__curAgentPhotoIndex - 1 < 0)
                __curAgentPhotoIndex = 4;
            else
                __curAgentPhotoIndex--;
            UcPhotoVM = UcPhotoVMLst[__curAgentPhotoIndex];
            RaisePropertyChanged("wNumOfPhoto");
        }

        private void OnSearchTypeCommand() {
            CreatePopup(
                typeof(Agent.Popup.View.PopupByCageItemView), "",
                new ModelBase() { bAgentCodeIn = GetAgentSummaryRt == null ? null : GetAgentSummaryRt.pAgentCodeIn, bMsg = "AgentCredit" },
                true,
                ActionType.NONE);
        }

        private void OnSearchTypeCommand(string pAgentCodeIn) {
            CreatePopup(
                typeof(Agent.Popup.View.PopupByCageItemView), "",
                new ModelBase() { bAgentCodeIn = pAgentCodeIn, bMsg = "AgentCredit" },
                true,
                ActionType.NONE);
        }

        private void OnRightBarClickCommand() {
            ShowCRMRightBar = !ShowCRMRightBar;
        }

        private void OnTopBarClickCommand() {
            ShowCRMTopBar = !ShowCRMTopBar;
        }

        private void OnShowMDBossTelNoCommand() {

            if (!VisMDBossTelNo) {
                AuthorizedModel _Authorized = __Authorized;
                __Authorized = null;

                SearchStr = "查數易 - 幕老電話號碼";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.AGENT_SUMMARY, bType = "ShowMDBossTelNo" }, ViewModelCode.AGENT_SUMMARY, _Authorized);
                SearchStr = "";
            }

        }

        private void OnShowMDBossIDNoCommand() {

            if (!VisMDBossIDNo) {
                AuthorizedModel _Authorized = __Authorized;
                __Authorized = null;

                SearchStr = "查數易 - 幕老證件號碼";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.AGENT_SUMMARY, bType = "ShowMDBossIDNo" }, ViewModelCode.AGENT_SUMMARY, _Authorized);
                SearchStr = "";
            }

        }

        private void OnIDNoCommand() {

            if (!VisIDNo) {
                AuthorizedModel _Authorized = __Authorized;
                __Authorized = null;

                SearchStr = "查數易 - 證件號碼";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.AGENT_SUMMARY, bType = "ShowIDNo" }, ViewModelCode.AGENT_SUMMARY, _Authorized);
                SearchStr = "";
            }

        }

        private void OnShowTelNoCommand() {

            if (!VisTelNo) {
                AuthorizedModel _Authorized = __Authorized;
                __Authorized = null;

                SearchStr = "查數易 - 電話號碼";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.AGENT_SUMMARY, bType = "ShowTelNo" }, ViewModelCode.AGENT_SUMMARY, _Authorized);
                SearchStr = "";
            }

        }

        private void OnShowTelNoColumnCommand() {

            if (!VisTelNoColumn) {
                AuthorizedModel _Authorized = __Authorized;
                __Authorized = null;

                SearchStr = "查數易 - 授權人表電話號碼";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.AGENT_SUMMARY, bType = "ShowTelNoColumn" }, ViewModelCode.AGENT_SUMMARY, _Authorized);
                SearchStr = "";
            }

        }



        private void OnShowAddressCommand() {
            if (!VisAddress) {
                AuthorizedModel _Authorized = __Authorized;
                __Authorized = null;

                SearchStr = "查數易 - 地址";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.AGENT_SUMMARY, bType = "ShowAddress" }, ViewModelCode.AGENT_SUMMARY, _Authorized);
                SearchStr = "";
            }
        }

        private void OnShowECommunicationCommand() {
            AuthorizedModel _Authorized = __Authorized;
            __Authorized = null;

            SearchStr = "查數易 - 數碼通訊";

            if (Check_RoleFunction("VIEW", ViewModelCode.AGENT_FOLLOW_ECOMMUNICATION) && AgentFollowDtlList.Any(x => x.wUsrRid.Equals(LoginInfo.wUserRid))) {
                Check_ActionCodeProcess("VIEW", new ModelBase { bFunctionCd = ViewModelCode.AGENT_FOLLOW_ECOMMUNICATION, bType = "ShoweCommunication" }, ViewModelCode.AGENT_FOLLOW_ECOMMUNICATION, _Authorized);
            } else {
                Check_ActionCodeProcess("VIEW", new ModelBase { bFunctionCd = ViewModelCode.AGENT_ECOMMUNICATION, bType = "ShoweCommunication" }, ViewModelCode.AGENT_ECOMMUNICATION, _Authorized);
            }


            SearchStr = "";
        }

        private void OnShowAgentFollowHistoryCommand() {
            AuthorizedModel _Authorized = __Authorized;
            __Authorized = null;

            SearchStr = "查數易 - 歷史跟進人";
            Check_ActionCodeProcess("VIEW", new ModelBase { bFunctionCd = ViewModelCode.AGENT_FOLLOWHISTORY, bType = "AGENT_FOLLOWHISTORY" }, ViewModelCode.AGENT_FOLLOWHISTORY, _Authorized);
            SearchStr = "";
        }

        private void OnShowHiddenPlay_WLCommand() {
            if (wIsHiddenPlay_WL == 'Y') {
                wIsHiddenPlay_WL = 'N';
                SearchStr = "查數易 - 最近輸贏數 - 顯示保密玩";
                Check_ActionCodeProcess("SHOWHIDDENPLAY", new ModelBase { bFunctionCd = ViewModelCode.AGENT_SUMMARY, bType = "wIsHiddenPlay_WL" }, ViewModelCode.AGENT_SUMMARY, null);
                SearchStr = "";
            }else
                _LastWinLoss_UcPagerVM.PageNum = 1;
        }

        private void OnShowHiddenPlay_RbCommand() {
            if (wIsHiddenPlay_Rb == 'Y') {
                wIsHiddenPlay_Rb = 'N';
                SearchStr = "查數易 - 轉碼概況 - 顯示保密玩";
                Check_ActionCodeProcess("SHOWHIDDENPLAY", new ModelBase { bFunctionCd = ViewModelCode.AGENT_SUMMARY, bType = "wIsHiddenPlay_Rb" }, ViewModelCode.AGENT_SUMMARY, null);
                SearchStr = "";
            }else
                Load_AgentRollingAmt();
        }
        private void OnShowHiddenPlay_CACommand() {
            if (wIsHiddenPlay_CA == 'Y') {
                wIsHiddenPlay_CA = 'N';
                SearchStr = "查數易 - 集團概況 - 顯示保密玩";
                Check_ActionCodeProcess("SHOWHIDDENPLAY", new ModelBase { bFunctionCd = ViewModelCode.AGENT_SUMMARY, bType = "wIsHiddenPlay_CA" }, ViewModelCode.AGENT_SUMMARY, null);
                SearchStr = "";
            }
            else
                Load_AgentSummary_CompAll();
        }
        private void Set_AgentRelation(Char pOtherAgent) {
            if (CreditControlAgent != null) {
                if (CreatePopup(typeof(Base.View.Popup.PopupAgentRelateView).Module.Name,
                    typeof(Base.View.Popup.PopupAgentRelateView).FullName,
                    "CREDIT_CONTROL_AGENTRELATE",
                    new ModelBase() { bAgentCodeIn = CreditControlAgent.wAgentCodeIn, bRt = new Base.BaseService.GetAgentRelationRt() { pAgentCodeIn = CreditControlAgent.wAgentCodeIn, pOtherAgent = pOtherAgent } },
                    false,
                    ActionType.EDIT)) {
                    if (pOtherAgent == 'N') {
                        Load_RelateAgentData(CreditControlAgent.wAgentCodeIn);
                    } else {
                        Load_RelateAgent_OtherData(CreditControlAgent.wAgentCodeIn);
                    }
                }
            }
        }

        private async void Load_RelateAgentData(string pAgentCodeIn) {
            Base.BaseService.GetAgentRelation_DisplayRp _u = await GetAgentRelation_Display(pAgentCodeIn, 'N');

            if (_u.wRecordCount > 0) {
                RelateAgentData = new ObservableCollection<Base.BaseService.GetAgentRelation_DisplayResult>(_u.wLst);
            } else {
                RelateAgentData = null;
            }
        }

        private async void Load_RelateAgent_OtherData(string pAgentCodeIn) {
            Base.BaseService.GetAgentRelation_DisplayRp _u = await GetAgentRelation_Display(pAgentCodeIn, 'Y');

            if (_u.wRecordCount > 0) {
                RelateAgent_OtherData = new ObservableCollection<Base.BaseService.GetAgentRelation_DisplayResult>(_u.wLst);
            } else {
                RelateAgent_OtherData = null;
            }
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case ViewModelCode.AGENTLST:
                    if (pActionType == "MDEDIT") {
                        CreatePage(typeof(AgentDtlMDBossView).Module.Name, typeof(AgentDtlMDBossView).FullName, "AGENTDTL", pParam, pParam.bActionType);
                    } else {
                        if (base.BaseIsTelB) {
                            CreatePage(typeof(AgentDtlV2View).Module.Name, typeof(AgentDtlV2View).FullName, "AGENTDTL", pParam, pParam.bActionType);
                        } else {
                            CreatePage(typeof(AgentDtlView).Module.Name, typeof(AgentDtlView).FullName, "AGENTDTL", pParam, pParam.bActionType);
                        }
                    }


                    break;

                case ViewModelCode.AGENTREMARKHISLST:
                    CreatePage(typeof(AgentRemarkHisDtlView).Module.Name, typeof(AgentRemarkHisDtlView).FullName, "AGENTREMARKHISDTL", pParam, pParam.bActionType);
                    break;

                case ViewModelCode.UCPHOTOENLARGE:
                    if (pActionType == "DELETE") {
                        DeleteAgentDoc(pParam.bData);
                    } else if (pActionType == "EXPORT")
                        DownLoadAgentDoc(pParam.bData);
                    break;

                case ViewModelCode.POPUPUPLOADFILE:
                    if (pActionType == "DELETE") {
                        DeleteAgentDoc(pParam.bData);
                    } else if (pActionType == "EXPORT") {
                        DownLoadAgentDoc(pParam.bData);
                    } else {
                        CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PopupUploadFileView", ViewModelCode.POPUPUPLOADFILE, pParam, true, pParam.bActionType, true, false);
                    }
                    break;

                case ViewModelCode.POPUPCRMUPLOADFILE:
                    if (pActionType == "DELETE") {
                        DeleteAgentRelatedDoc(pParam.bData);
                    } else if (pActionType == "EXPORT") {
                        DownLoadAgentRelatedDoc(pParam.bData);
                    } else {
                        CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PopupCRMUploadFileView", ViewModelCode.POPUPCRMUPLOADFILE, pParam, true, pParam.bActionType, true, false);
                        Load_AgentRelatedDoc();
                    }
                    break;

                case "MDBOSS":
                case "AGENTREMARK":
                case "CUSTOMER":
                case "COMPALLSTATUS":
                case "CREDITSTATUS":
                case "CREDITCONTROL":
                case "LASTESTWINLOSS":
                case "POKERLASTESTWINLOSS":
                case "ROLLINGAMT":
                case "AGENTDOC":
                case "AGENTRELATEDDOC":
                case "POINTSSTATUS":
                case "SCMCUSTSTATUS":
                case "CREDITSTATUS_V2":
                case "REMITTANCE":
                case "SUNPOSEXP":
                    __Authorized = Authorized;

                    Show_Detail(pFunctionCd);

                    break;

                case "MEMBERCARD":
                    if (pActionType == "SHOWMEMBERIDNO" && pParam.bType == "ShowMemberIDNo") {
                        var selectedRecord = (GetAgentCardInfoResult)pParam.bData;
                        selectedRecord.IsIDNoEnabled = false;
                        selectedRecord.wShowIDNo = selectedRecord.wIdNo;
                    } else if (pActionType == "SHOWMEMBERTELNO" && pParam.bType == "ShowMemberTelNo") {
                        var selectedRecord = (GetAgentCardInfoResult)pParam.bData;
                        selectedRecord.IsTelNoEnabled = false;
                        selectedRecord.wShowTelNo = selectedRecord.wTelNo;
                    } else {
                        __Authorized = Authorized;

                        Show_Detail(pFunctionCd);
                    }

                    break;
                case "AGENT_SUMMARY":

                    if (pParam is AgentSummaryDetailLstModel) {
                        __Authorized = Authorized;
                        if (((AgentSummaryDetailLstModel)pParam).pIsDetailLst) {
                            foreach (string DetailTitle in __detailTitleLst) {
                                Check_ActionCodeProcess("VIEW", null, DetailTitle, __Authorized, true);
                            }
                        }
                    }


                    if (pActionType == "SEARCH_SECRET") {
                        if (pParam.bType == "ShowTelNo") VisTelNo = true;
                        else if (pParam.bType == "ShowAddress") VisAddress = true;
                        else if (pParam.bType == "ShowTelNoColumn") VisTelNoColumn = true;
                        else if (pParam.bType == "ShowMDBossTelNo") VisMDBossTelNo = true;
                        else if (pParam.bType == "ShowMDBossIDNo") VisMDBossIDNo = true;
                        else if (pParam.bType == "ShowIDNo") VisIDNo = true;
                        //else if (pParam.bType == "ShowMDBossDtl") ShowMDBossDtl = true;
                    }

                    if (pActionType == "SHOWHIDDENPLAY") {
                        if (pParam.bType == "wIsHiddenPlay_Rb") {
                            wIsHiddenPlay_Rb = 'Y';
                            Load_AgentRollingAmt();
                        } else if (pParam.bType == "wIsHiddenPlay_WL") {
                            wIsHiddenPlay_WL = 'Y';
                            _LastWinLoss_UcPagerVM.PageNum = 1;
                        } else if (pParam.bType == "wIsHiddenPlay_CA") {
                            wIsHiddenPlay_CA = 'Y';
                            Load_AgentSummary_CompAll();
                        }
                    }

                    if (pActionType == "UPDATE")
                        if ((string)pParam.bData == "CheckIVR") {

                            if (SysInfo.IsTelB) {
                                CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVR_TelBView), "CheckIVR", new RollsMary.Base.Model.ActionByModel() {
                                    IVRType = IVRType.CHECKING_PWD,
                                    pAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                                    pUpLvlAgentCodeIn = AgentSummaryData.wUpLvlAgentCodeIn,
                                    pType = AgentSummaryData.wType
                                });
                            } else {
                                CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVRView), "CheckIVR", new RollsMary.Base.Model.ActionByModel() {
                                    IVRType = IVRType.CHECKING_PWD,
                                    pAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                                    pUpLvlAgentCodeIn = AgentSummaryData.wUpLvlAgentCodeIn,
                                    pType = AgentSummaryData.wType,
                                    pUpdBy = base.UpdateUserRid ?? 0
                                });
                            }

                        } else if ((string)pParam.bData == "MDEDIT_Auth") {
                            CreatePage(typeof(AgentDtlMDBossView).Module.Name, typeof(AgentDtlMDBossView).FullName, "AGENT_SUMMARY", pParam, pParam.bActionType);
                        } else if ((string)pParam.bData == "IVRStatus") {
                            if (CheckAgentIVRResult.has_mapped == "Y") {
                                CreatePopup(typeof(PopupIVRStatusView), "", new ModelBase() {
                                    bData = CheckAgentIVRResult,
                                    bFunctionCd = ViewModelCode.IVRSTATUS,
                                    bAgentCodeIn = AgentSummaryData.wAgentCodeIn
                                });
                            } else {
                                ShowMessage(DialogType.Warning, "戶口apps未激活");
                            }
                        }

                    break;


                case "AGENTDTL":
                    if (base.BaseIsTelB) {
                        CreatePage(typeof(AgentDtlV2View).Module.Name, typeof(AgentDtlV2View).FullName, "AGENTDTL", pParam, pParam.bActionType);
                    } else {
                        CreatePage(typeof(AgentDtlView).Module.Name, typeof(AgentDtlView).FullName, "AGENTDTL", pParam, pParam.bActionType);
                    }
                    break;

                case ViewModelCode.AGENT_ECOMMUNICATION:
                case ViewModelCode.AGENT_FOLLOW_ECOMMUNICATION:

                    CreatePopup(typeof(RollsMary.Agent.View.Popup.PopUpAgent_eCommunicationView), "",
                        new ModelBase() {
                            bRowID = AgentSummaryData.RowID,
                            // bAgentCodeIn = CreditControlAgent.wAgentCodeIn, bRt = new Base.BaseService.GetAgentRelationRt() { pAgentCodeIn = CreditControlAgent.wAgentCodeIn }
                            bAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                            bData = AgentSummaryData,
                            bFunctionCd = ViewModelCode.AGENT_ECOMMUNICATION

                        },
                            true, ActionType.EDIT);

                    break;

                case ViewModelCode.AGENT_FOLLOWHISTORY:
                    CreatePopup(typeof(RollsMary.Agent.View.Popup.PopUpAgent_AgentFollowHistoryView), "",
                           new ModelBase() {
                               bRowID = AgentSummaryData.RowID,
                               // bAgentCodeIn = CreditControlAgent.wAgentCodeIn, bRt = new Base.BaseService.GetAgentRelationRt() { pAgentCodeIn = CreditControlAgent.wAgentCodeIn }
                               bAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                               bFunctionCd = ViewModelCode.AGENT_FOLLOWHISTORY

                           },
                          true, ActionType.EDIT);

                    break;
                case ViewModelCode.AGENTEXT:
                    CreatePopup(typeof(AgentExtView), "", new ModelBase() {
                        bRowID = AgentSummaryData.RowID,
                        bData = AgentSummaryData,
                        bFunctionCd = ViewModelCode.AGENTEXT,
                    }, true, ActionType.EDIT);

                    break;

                case ViewModelCode.AGENTEXTMEMBERSHIPDTL:
                    CreatePopup(typeof(AgentExtMembershipView), "", new ModelBase() {
                        bRowID = AgentSummaryData.RowID,
                        bData = AgentSummaryData,
                        bFunctionCd = ViewModelCode.AGENTEXTMEMBERSHIPDTL,
                    }, true, ActionType.EDIT);
                    break;

                case ViewModelCode.MDAGENTINFODTL:
                    //CreatePage("RollsMary.Marketing.dll", "RollsMary.Marketing.View.MDAgentInfoDtlView", ViewModelCode.MDAGENTINFODTL, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn });

                    MDAgentInfoModel _mdAgentInfoModel = new MDAgentInfoModel {
                        AgentCodeIn = AgentSummaryData.wAgentCodeIn,
                        AgentCode_Display = AgentSummaryData.wAgentCode_Display,
                        AgentCName = AgentSummaryData.wCName
                    };

                    CreatePopup("RollsMary.Marketing.dll", "RollsMary.Marketing.View.PopUp.PopUpMDAgentInfoDtlCefView", "PopUpMDAgentInfoDtlCefView", new ModelBase() { bData = _mdAgentInfoModel }, true, ActionType.UPDATE, true, false);
                    break;

                case ViewModelCode.AGENTSMSMESSAGE:
                    CreatePage("RollsMary.Agent.dll", "RollsMary.Agent.View.AgentSMSMessageView", ViewModelCode.AGENTSMSMESSAGE, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn, bRowID = AgentSummaryData.RowID });
                    break;

                case ViewModelCode.POPUPAGENTACCOUNTTYPEDTL:
                    CreatePopup(typeof(View.Popup.PopupAgentAccountTypeDtlView), "", new ModelBase() {
                        bRowID = AgentSummaryData.RowID,
                        bData = AgentSummaryData,
                        bAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                        bFunctionCd = ViewModelCode.POPUPAGENTACCOUNTTYPEDTL,
                    }, true, ActionType.EDIT);
                    break;
                case UNLOCK_IVR:
                    CreatePopup(typeof(AgentAccountLockLstView), "", new ModelBase() {
                        bAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                        bData = AgentSummaryData,
                        bType = "IVR_LOCK",
                        bFunctionCd = ViewModelCode.AGENTACCOUNTLOCK,
                    }, true, ActionType.SEARCH);
                    break;
                case UNLOCK_ACCOUNT:
                    CreatePopup(typeof(AgentAccountLockLstView), "", new ModelBase() {
                        bAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                        bData = AgentSummaryData,
                        bType = "ACCOUNT_LOCK",
                        bFunctionCd = ViewModelCode.AGENTACCOUNTLOCK,
                    }, true, ActionType.SEARCH);
                    break;
            }
        }

        private void OpenDetailLst() {
            __Authorized = null;

            Check_ActionCodeProcess(ViewModelCode.PASS_SUMMARY, new AgentSummaryDetailLstModel { pIsDetailLst = true }, ShowTypeLst.AGENT_SUMMARY, __Authorized, true);

            //foreach (string DetailTitle in __detailTitleLst) {
            //    if (!Check_RoleFunction("VIEW", DetailTitle))
            //        continue;

            //    Check_ActionCodeProcess("VIEW", null, DetailTitle, __Authorized);
            //}
        }

        private void CloseDetailPage() {
            IsShowAgentRemarkDtl = false;
            IsShowCustomerDtl = false;
            IsShowCompAllStatusDtl = false;
            IsShowPointsStatusDtl = false;
            IsShowCreditStatusDtl = false;
            IsShowCreditControlDtl = false;
            IsShowLastestWinLossDtl = false;
            IsShowPokerLastestWinLossDtl = false;
            IsShowMemberCardDtl = false;
            IsShowSunPosExpDtl = false;
            IsShowRollingAmtDtl = false;
            IsShowAgentDocDtl = false;
            IsShowCreditStatus_V2Dtl = false;
            IsShowAgentRelatedDocDtl = false;
            IsShowRemittanceDtl = false;
            IsShowMDBossDtl = false;
        }

        private void OnSwitchPageCommand() {
            CreatePage(typeof(View.CRMDashboardView).Module.Name,
                         typeof(View.CRMDashboardView).FullName,
                         "AGENTCRMDASHBOARD",
                         new ModelBase() { bRt = GetAgentSummaryRt },
                         ActionType.SWITCH);
        }

        private string GetCurrencySummary(List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result> pdata) {
            var result = pdata.GroupBy(d => d.wCurrCode).Select(
            g => new {
                Key = g.Select(s => s.wCurrCode).First(),
                Value = Convert_10K(g.Sum(s => s.wOutstanding - s.wHoldIOUAmountDiff))
            });

            string currencySummary = Lang.txtDetailInfo + " (";

            int countResult = 1;
            foreach (var item in result) {
                string currencyChinese = CurrCodeLst.Options.Where(p => p.Key == item.Key.ToString()).Select(p => p.Title).FirstOrDefault() ?? string.Empty;

                if (result.Count() == countResult)
                    currencySummary += currencyChinese + ":" + item.Value;
                else
                    currencySummary += currencyChinese + ":" + item.Value + ", ";
                countResult++;
            }

            return currencySummary + ")";
        }


        private void OnAddNewVIPPerson() {
            var _param = new ModelBase() { bActionType = ActionType.INSERT, bAgentCodeIn = this.AgentCodeIn };
            CreatePopup("RollsMary.VIP.dll", "RollsMary.VIP.View.PersonDtlView", "", _param, true, _param.bActionType);
        }

        private void OnAddRollingCentreCommand() {
            CreatePage("RollsMary.Rolling.dll", "RollsMary.Rolling.View.RollingCenterDtlView", ViewModelCode.ROLLCENTERDTL, new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd, bAgentCodeIn = AgentSummaryData.wAgentCodeIn, bRowID = 0 }, ActionType.INSERT);
        }

        private void OnEditMDAgent() {
            Check_ActionCodeProcess("INSERT", new ModelBase() { bActionType = ActionType.INSERT, bRowID = 0 }, "MDAGENTINFODTL");

        }

        private void EditAgentSMSType() {
            Check_ActionCodeProcess("UPDATE", new ModelBase() { bActionType = ActionType.UPDATE, bRowID = 0 }, "AGENTSMSMESSAGE");

        }
        private async void OnReladData(MessengerAction pMessage) {

            if (pMessage == MessengerAction.RETURN_REFRESH) {
                //Load_AgentSummary(base.UpdateUserRid);
                GetAgentSummaryRt.bUsrId = base.UpdateUserRid.ToString();
                var _Task_agentSummaryRp = __repository.GetAgentSummary(GetAgentSummaryRt);
                GetAgentSummaryRp _agentSummaryRp = await _Task_agentSummaryRp;
                if (_agentSummaryRp.msg == "OK") {
                    GetAgentSummaryResult _rtn = _agentSummaryRp.wData;
                    if (_rtn != null) {
                        AgentSummaryData = _rtn;
                    }
                }
            }
        }

        private void OnShowMemberIDTelNoCommand(object pValue) {
            string _pShowField = (pValue as object[])[0].ToString();
            string _pValue = (pValue as object[]).Count() > 1 ? (pValue as object[])[1].ToString() : "";
            object _pRecord = (pValue as object[]).Count() > 2 ? (pValue as object[])[2] : null;
            GetAgentCardInfoResult GetAgentCardInfoResult = new GetAgentCardInfoResult();

            switch (_pShowField) {
                case "ShowMemberIDNo":
                    SearchStr = "會員卡 - 證件號碼";
                    GetAgentCardInfoResult = _pRecord as GetAgentCardInfoResult;
                    Check_ActionCodeProcess("SHOWMEMBERIDNO", new ModelBase { bFunctionCd = ViewModelCode.AGENT_SUMMARY, bData = GetAgentCardInfoResult, bType = "ShowMemberIDNo" }, "MEMBERCARD", null);
                    SearchStr = "";
                    break;

                case "ShowMemberTelNo":
                    SearchStr = "會員卡 - 電話號碼";
                    GetAgentCardInfoResult = _pRecord as GetAgentCardInfoResult;
                    Check_ActionCodeProcess("SHOWMEMBERTELNO", new ModelBase { bFunctionCd = ViewModelCode.AGENT_SUMMARY, bData = GetAgentCardInfoResult, bType = "ShowMemberTelNo" }, "MEMBERCARD", null);
                    SearchStr = "";
                    break;
            }

        }

        #endregion private functions



        #region CustWinLoss : 最近輸贏數

        private UcDateTimePeriodViewModel _LastWinLoss_UcDateTimePeriodVM;
        public UcDateTimePeriodViewModel LastWinLoss_UcDateTimePeriodVM {
            get {
                if (_LastWinLoss_UcDateTimePeriodVM == null) {

                    _LastWinLoss_UcDateTimePeriodVM = new UcDateTimePeriodViewModel();
                    //_LastWinLoss_UcDateTimePeriodVM.IsShowTime = false;
                    _LastWinLoss_UcDateTimePeriodVM.IsShowDateShift = false;
                    LastWinLoss_UcDateTimePeriodVM.wFmDateTime = LastWinLoss_UcDateTimePeriodVM.wToDateTime = DateTime.Now;
                    LastWinLoss_UcDateTimePeriodVM.VisTxtDate = Visibility.Collapsed;
                    LastWinLoss_UcDateTimePeriodVM.txtDate = Lang.txtDateOption + ":";
                }
                return _LastWinLoss_UcDateTimePeriodVM;
            }
            set { Set(() => LastWinLoss_UcDateTimePeriodVM, ref _LastWinLoss_UcDateTimePeriodVM, value); }
        }


        private async void OnExportCustWinLossCommand() {
            // IsBusy = true;

            try {
                if (AgentSummaryData == null)
                    return;

                DateTime? _startDate = DateTime.Today;
                DateTime? _endDate = null;
                DateTime? _startDT = null;
                DateTime? _endDT = null;

                if (CustWinLossPeriodType == "ALL") {
                    _startDate = null;
                } else if (CustWinLossPeriodType == "WEEK" || string.IsNullOrEmpty(CustWinLossPeriodType)) {
                    _startDate = DateTime.Today.AddDays(-7).Date;
                } else if (CustWinLossPeriodType == "MONTH") {
                    _startDate = DateTime.Today.AddMonths(-1).Date;
                } else if (CustWinLossPeriodType == "YEAR") {
                    _startDate = DateTime.Today.AddYears(-1).Date;
                } else if (CustWinLossPeriodType == "48HRS") {
                    _startDate = DateTime.Today.AddDays(-2).Date;
                } else if (CustWinLossPeriodType == "DEFINED") {
                    _startDT = LastWinLoss_UcDateTimePeriodVM.wFmDateTime;
                    _endDT = LastWinLoss_UcDateTimePeriodVM.wToDateTime;
                } else {
                    _startDate = null;
                }

                String strExtend = string.Format("pReport={0}&pAgentCodeIn={1}&pStartDate={2}&pEndDate={3}&pPlayType={4}&pChipType={5}&pLineGrp={6}&pLocation={7}&pCompNo={8}&pCurrCode={9}&pStartDT={10}&pEndDT={11}&bSort={12}&bPageSize={13}&bPageNum={14}"
                                            , "rLatestWinLoss", AgentSummaryData.wAgentCodeIn, Utils.DateTimeToString(_startDate, ConstantString.STR_DATETIME), Utils.DateTimeToString(_endDate, ConstantString.STR_DATETIME)
                                            , CustWinLossPlayType, CustWinLossChipType, Share.Global.LoginInfo.wLineGrp, CustWinLossLocation, CustWinLossCompany, CustWinLossCurrency
                                            , Utils.DateTimeToString(_startDT, ConstantString.STR_DATETIME), Utils.DateTimeToString(_endDT, ConstantString.STR_DATETIME)
                                            , _LastWinLoss_UcPagerVM.SortParam, 999999, 1);

                string pFunctionCd = "LASTESTWINLOSS";

                GenAccessTokenRp _rp = await __repository.GenAccessToken(strExtend);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _gRp = await __repository.GetExcelExport(_rp.bToken);
                    if (_gRp.msg == "OK") {
                        if (_gRp.pData == null || _gRp.pData.Length == 0)
                            throw new Share.Helper.CustomException(Lang.global_msgNoRecord);
                        Open_Files(_gRp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _gRp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (Share.Helper.CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                //  IsBusy = false;
            }
        }


        #endregion CustWinLoss : 最近輸贏數


        //======================= Version 2============================

        #region Header Visibilty

        private bool __IsShowAgentRemark = false;
        private bool __IsShowAgentRemarkDtl = false;

        public bool IsShowAgentRemark { get { return __IsShowAgentRemark; } set { Set(() => IsShowAgentRemark, ref __IsShowAgentRemark, value); } }
        public bool IsShowAgentRemarkDtl { get { return __IsShowAgentRemarkDtl; } set { Set(() => IsShowAgentRemarkDtl, ref __IsShowAgentRemarkDtl, value); } }

        private bool __IsShowCustomer = false;
        private bool __IsShowCustomerDtl = false;

        public bool IsShowCustomer { get { return __IsShowCustomer; } set { Set(() => IsShowCustomer, ref __IsShowCustomer, value); } }
        public bool IsShowCustomerDtl { get { return __IsShowCustomerDtl; } set { Set(() => IsShowCustomerDtl, ref __IsShowCustomerDtl, value); } }

        private bool __IsShowCompAllStatus = false;
        private bool __IsShowCompAllStatusDtl = false;

        public bool IsShowCompAllStatus { get { return __IsShowCompAllStatus; } set { Set(() => IsShowCompAllStatus, ref __IsShowCompAllStatus, value); } }
        public bool IsShowCompAllStatusDtl { get { return __IsShowCompAllStatusDtl; } set { Set(() => IsShowCompAllStatusDtl, ref __IsShowCompAllStatusDtl, value); } }

        private bool __IsShowPointsStatus = false;
        private bool __IsShowPointsStatusDtl = false;

        public bool IsShowPointsStatus { get { return __IsShowPointsStatus; } set { Set(() => IsShowPointsStatus, ref __IsShowPointsStatus, value); } }
        public bool IsShowPointsStatusDtl { get { return __IsShowPointsStatusDtl; } set { Set(() => IsShowPointsStatusDtl, ref __IsShowPointsStatusDtl, value); } }

        private bool __IsShowCustomerInfo = false;
        private bool __IsShowCustomerInfoDtl = false;

        public bool IsShowCustomerInfo { get { return __IsShowCustomerInfo; } set { Set(() => IsShowCustomerInfo, ref __IsShowCustomerInfo, value); } }
        public bool IsShowCustomerInfoDtl { get { return __IsShowCustomerInfoDtl; } set { Set(() => IsShowCustomerInfoDtl, ref __IsShowCustomerInfoDtl, value); } }

        private bool __IsShowCreditStatus = false;
        private bool __IsShowCreditStatusDtl = false;

        public bool IsShowCreditStatus { get { return __IsShowCreditStatus; } set { Set(() => IsShowCreditStatus, ref __IsShowCreditStatus, value); } }
        public bool IsShowCreditStatusDtl { get { return __IsShowCreditStatusDtl; } set { Set(() => IsShowCreditStatusDtl, ref __IsShowCreditStatusDtl, value); } }

        private bool __IsShowCreditControl = false;
        private bool __IsShowCreditControlDtl = false;

        public bool IsShowCreditControl { get { return __IsShowCreditControl; } set { Set(() => IsShowCreditControl, ref __IsShowCreditControl, value); } }
        public bool IsShowCreditControlDtl { get { return __IsShowCreditControlDtl; } set { Set(() => IsShowCreditControlDtl, ref __IsShowCreditControlDtl, value); } }

        private bool __IsShowLastestWinLoss = false;
        private bool __IsShowLastestWinLossDtl = false;

        public bool IsShowLastestWinLoss { get { return __IsShowLastestWinLoss; } set { Set(() => IsShowLastestWinLoss, ref __IsShowLastestWinLoss, value); } }
        public bool IsShowLastestWinLossDtl { get { return __IsShowLastestWinLossDtl; } set { Set(() => IsShowLastestWinLossDtl, ref __IsShowLastestWinLossDtl, value); } }


        public bool IsShowHiddenPlay { get { return Check_RoleFunction("SHOWHIDDENPLAY", "AGENT_SUMMARY"); } set { } }
        private bool __IsShowPokerLastestWinLoss = false;
        private bool __IsShowPokerLastestWinLossDtl = false;
        public bool IsShowPokerLastestWinLoss { get { return __IsShowPokerLastestWinLoss; } set { Set(() => IsShowPokerLastestWinLoss, ref __IsShowPokerLastestWinLoss, value); } }
        public bool IsShowPokerLastestWinLossDtl { get { return __IsShowPokerLastestWinLossDtl; } set { Set(() => IsShowPokerLastestWinLossDtl, ref __IsShowPokerLastestWinLossDtl, value); } }

        private bool __IsShowMemberCard = false;
        private bool __IsShowMemberCardDtl = false;

        public bool IsShowMemberCard { get { return __IsShowMemberCard; } set { Set(() => IsShowMemberCard, ref __IsShowMemberCard, value); } }
        public bool IsShowMemberCardDtl { get { return __IsShowMemberCardDtl; } set { Set(() => IsShowMemberCardDtl, ref __IsShowMemberCardDtl, value); } }

        private bool __IsShowSunPosExp = false;
        private bool __IsShowSunPosExpDtl = false;

        public bool IsShowSunPosExp { get { return __IsShowSunPosExp; } set { Set(() => IsShowSunPosExp, ref __IsShowSunPosExp, value); } }
        public bool IsShowSunPosExpDtl { get { return __IsShowSunPosExpDtl; } set { Set(() => IsShowSunPosExpDtl, ref __IsShowSunPosExpDtl, value); } }

        private bool __IsShowRemittance = false;
        private bool __IsShowRemittanceDtl = false;

        public bool IsShowRemittance { get { return __IsShowRemittance; } set { Set(() => IsShowRemittance, ref __IsShowRemittance, value); } }
        public bool IsShowRemittanceDtl { get { return __IsShowRemittanceDtl; } set { Set(() => IsShowRemittanceDtl, ref __IsShowRemittanceDtl, value); } }

        private bool __IsShowRollingAmt = false;
        private bool __IsShowRollingAmtDtl = false;

        public bool IsShowRollingAmt { get { return __IsShowRollingAmt; } set { Set(() => IsShowRollingAmt, ref __IsShowRollingAmt, value); } }
        public bool IsShowRollingAmtDtl { get { return __IsShowRollingAmtDtl; } set { Set(() => IsShowRollingAmtDtl, ref __IsShowRollingAmtDtl, value); } }

        private bool __IsShowAgentDoc = false;
        private bool __IsShowAgentDocDtl = false;

        private bool __IsShowAgentRelatedDoc = false;
        private bool __IsShowAgentRelatedDocDtl = false;
        private bool __IsShowAgentRelate_OtherData = false;
        public bool IsShowAgentRelatedDoc { get { return __IsShowAgentRelatedDoc; } set { Set(() => IsShowAgentRelatedDoc, ref __IsShowAgentRelatedDoc, value); } }
        public bool IsShowAgentRelatedDocDtl { get { return __IsShowAgentRelatedDocDtl; } set { Set(() => IsShowAgentRelatedDocDtl, ref __IsShowAgentRelatedDocDtl, value); } }

        public bool IsShowAgentDoc { get { return __IsShowAgentDoc; } set { Set(() => IsShowAgentDoc, ref __IsShowAgentDoc, value); } }
        public bool IsShowAgentDocDtl { get { return __IsShowAgentDocDtl; } set { Set(() => IsShowAgentDocDtl, ref __IsShowAgentDocDtl, value); } }
        public bool IsShowAgentRelate_OtherData { get { return __IsShowAgentRelate_OtherData; } set { Set(() => IsShowAgentRelate_OtherData, ref __IsShowAgentRelate_OtherData, value); } }


        private bool __IsAgentDocChangePhoto = false;

        public bool IsAgentDocChangePhoto {
            get { return __IsAgentDocChangePhoto; }
            set { Set(() => IsAgentDocChangePhoto, ref __IsAgentDocChangePhoto, value); }
        }

        private bool __IsAgentDocChangePassport = false;

        public bool IsAgentDocChangePassport {
            get { return __IsAgentDocChangePassport; }
            set { Set(() => IsAgentDocChangePassport, ref __IsAgentDocChangePassport, value); }
        }

        private bool __IsAgentDocChangeID = false;

        public bool IsAgentDocChangeID {
            get { return __IsAgentDocChangeID; }
            set { Set(() => IsAgentDocChangeID, ref __IsAgentDocChangeID, value); }
        }

        private bool __IsAgentDocChangeApplicaion = false;

        public bool IsAgentDocChangeApplicaion {
            get { return __IsAgentDocChangeApplicaion; }
            set { Set(() => IsAgentDocChangeApplicaion, ref __IsAgentDocChangeApplicaion, value); }
        }

        private bool __IsAgentDocChangeSignature = false;

        public bool IsAgentDocChangeSignature {
            get { return __IsAgentDocChangeSignature; }
            set { Set(() => IsAgentDocChangeSignature, ref __IsAgentDocChangeSignature, value); }
        }

        private bool __IsShowExpUnlimitedCredit = false;

        public bool IsShowExpUnlimitedCredit { get { return __IsShowExpUnlimitedCredit; } set { Set(() => IsShowExpUnlimitedCredit, ref __IsShowExpUnlimitedCredit, value); } }

        private bool __IsShowUpLvlExpCreditAmt = false;
        public bool IsShowUpLvlExpCreditAmt { get { return __IsShowUpLvlExpCreditAmt; } set { Set(() => IsShowUpLvlExpCreditAmt, ref __IsShowUpLvlExpCreditAmt, value); } }

        private bool __IsShowCreditStatus_V2 = false;
        private bool __IsShowCreditStatus_V2Dtl = false;
        public bool IsShowCreditStatus_V2 { get { return __IsShowCreditStatus_V2; } set { Set(() => IsShowCreditStatus_V2, ref __IsShowCreditStatus_V2, value); } }
        public bool IsShowCreditStatus_V2Dtl { get { return __IsShowCreditStatus_V2Dtl; } set { Set(() => IsShowCreditStatus_V2Dtl, ref __IsShowCreditStatus_V2Dtl, value); } }

        public bool IsShowPopupIOURejectLog { get { return Check_RoleFunction("PREVIEW", "POPUPIOUREJECT"); } set { } }

        private bool __IsShowAccLabelN = false;
        public bool IsShowAccLabelN { get { return __IsShowAccLabelN; } set { Set(() => IsShowAccLabelN, ref __IsShowAccLabelN, value); } }
        private bool __IsShowAccLabelG = false;
        public bool IsShowAccLabelG { get { return __IsShowAccLabelG; } set { Set(() => IsShowAccLabelG, ref __IsShowAccLabelG, value); } }
        private bool __IsShowAccLabelA = false;
        public bool IsShowAccLabelA { get { return __IsShowAccLabelA; } set { Set(() => IsShowAccLabelA, ref __IsShowAccLabelA, value); } }
        private bool __IsShowAccLabelS = false;
        public bool IsShowAccLabelS { get { return __IsShowAccLabelS; } set { Set(() => IsShowAccLabelS, ref __IsShowAccLabelS, value); } }

        private bool __IsShowMDBoss = false;
        private bool __IsShowMDBossDtl = false;

        public bool IsShowMDBoss { get { return __IsShowMDBoss; } set { Set(() => IsShowMDBoss, ref __IsShowMDBoss, value); } }
        public bool IsShowMDBossDtl { get { return __IsShowMDBossDtl; } set { Set(() => IsShowMDBossDtl, ref __IsShowMDBossDtl, value); } }



        #endregion Header Visibilty

        #region Button Visibilty

        private Visibility _VisIndicator = Visibility.Visible;
        public Visibility VisIndicator { get { return _VisIndicator; } set { Set(() => VisIndicator, ref _VisIndicator, value); } }
        private Visibility _VisAuthentication = Visibility.Collapsed;
        public Visibility VisAuthentication { get { return _VisAuthentication; } set { Set(() => VisAuthentication, ref _VisAuthentication, value); } }

        private Visibility _VisEditAgent = Visibility.Collapsed;
        public Visibility VisEditAgent { get { return _VisEditAgent; } set { Set(() => VisEditAgent, ref _VisEditAgent, value); } }

        private Visibility _VisNewUnderAgent = Visibility.Collapsed;
        public Visibility VisNewUnderAgent { get { return _VisNewUnderAgent; } set { Set(() => VisNewUnderAgent, ref _VisNewUnderAgent, value); } }

        private Visibility _VisNewAuthorize = Visibility.Collapsed;
        public Visibility VisNewAuthorize { get { return _VisNewAuthorize; } set { Set(() => VisNewAuthorize, ref _VisNewAuthorize, value); } }

        private Visibility _VisWithdrawChipBook = Visibility.Collapsed;
        public Visibility VisWithdrawChipBook {
            get { return _VisWithdrawChipBook; }
            set {
                Set(() => VisWithdrawChipBook, ref _VisWithdrawChipBook, value);
                RaisePropertyChanged("VisFinancialCentre_active");
                RaisePropertyChanged("VisFinancialCentre_Inactive");
            }
        }

        public Visibility VisFinancialCentre_active {
            get {
                bool _rtn = VisWithdrawChipBook == Visibility.Visible && AgentSummaryData != null && AgentSummaryData.wStatus == 'A';
                return _rtn ? Visibility.Visible : Visibility.Collapsed;
            }
        }

        public Visibility VisFinancialCentre_Inactive {
            get {
                bool _rtn = VisWithdrawChipBook == Visibility.Visible && AgentSummaryData != null && AgentSummaryData.wStatus == 'I';
                return _rtn ? Visibility.Visible : Visibility.Collapsed;
            }
        }


        private Visibility _VisGroupMarkerInfo = Visibility.Collapsed;
        public Visibility VisGroupMarkerInfo { get { return _VisGroupMarkerInfo; } set { Set(() => VisGroupMarkerInfo, ref _VisGroupMarkerInfo, value); } }

        private Visibility _VisNewMarker = Visibility.Collapsed;
        public Visibility VisNewMarker { get { return _VisNewMarker; } set { Set(() => VisNewMarker, ref _VisNewMarker, value); } }

        private Visibility _VisSettleTranInstant = Visibility.Collapsed;
        public Visibility VisSettleTranInstant { get { return _VisSettleTranInstant; } set { Set(() => VisSettleTranInstant, ref _VisSettleTranInstant, value); } }

        private Visibility _VisSettleTranInstant_V3 = Visibility.Collapsed;
        public Visibility VisSettleTranInstant_V3 { get { return _VisSettleTranInstant_V3; } set { Set(() => VisSettleTranInstant_V3, ref _VisSettleTranInstant_V3, value); } }

        private Visibility _VisCreateLIMO = Visibility.Collapsed;
        public Visibility VisCreateLIMO { get { return _VisCreateLIMO; } set { Set(() => VisCreateLIMO, ref _VisCreateLIMO, value); } }

        private Visibility _VisEditMDAgentCommand = Visibility.Collapsed;
        public Visibility VisEditMDAgentCommand { get { return _VisEditMDAgentCommand; } set { Set(() => VisEditMDAgentCommand, ref _VisEditMDAgentCommand, value); } }

        private Visibility _VisNewExp = Visibility.Collapsed;
        public Visibility VisNewExp { get { return _VisNewExp; } set { Set(() => VisNewExp, ref _VisNewExp, value); } }

        private Visibility _VisEditCredit = Visibility.Collapsed;
        public Visibility VisEditCredit { get { return _VisEditCredit; } set { Set(() => VisEditCredit, ref _VisEditCredit, value); } }

        private Visibility _VisLatestSalary = Visibility.Collapsed;
        public Visibility VisLatestSalary { get { return _VisLatestSalary; } set { Set(() => VisLatestSalary, ref _VisLatestSalary, value); } }

        private Visibility _VisNew2ndShareHolderGroup = Visibility.Collapsed;
        public Visibility VisNew2ndShareHolderGroup { get { return _VisNew2ndShareHolderGroup; } set { Set(() => VisNew2ndShareHolderGroup, ref _VisNew2ndShareHolderGroup, value); } }

        private Visibility _VisStoreCTransferTo = Visibility.Collapsed;
        public Visibility VisStoreCTransferTo { get { return _VisStoreCTransferTo; } set { Set(() => VisStoreCTransferTo, ref _VisStoreCTransferTo, value); } }

        private Visibility _VisChipTranConvert = Visibility.Collapsed;
        public Visibility VisChipTranConvert { get { return _VisChipTranConvert; } set { Set(() => VisChipTranConvert, ref _VisChipTranConvert, value); } }

        private Visibility _VisChipTranCurrExchange = Visibility.Collapsed;
        public Visibility VisChipTranCurrExchange { get { return _VisChipTranCurrExchange; } set { Set(() => VisChipTranCurrExchange, ref _VisChipTranCurrExchange, value); } }

        private Visibility _VisChipTranDiscountChipExchange = Visibility.Collapsed;
        public Visibility VisChipTranDiscountChipExchange { get { return _VisChipTranDiscountChipExchange; } set { Set(() => VisChipTranDiscountChipExchange, ref _VisChipTranDiscountChipExchange, value); } }

        //private string _wDisplay = "N";
        //public string wDisplay { get { return _wDisplay; } set { Set(() => wDisplay, ref _wDisplay, value); } }

        private Visibility _VisAgentAuth = Visibility.Collapsed;
        public Visibility VisAgentAuth { get { return _VisAgentAuth; } set { Set(() => VisAgentAuth, ref _VisAgentAuth, value); } }

        private Visibility _VisShowAdvButton = Visibility.Visible;
        public Visibility VisShowAdvButton { get { return _VisShowAdvButton; } set { Set(() => VisShowAdvButton, ref _VisShowAdvButton, value); } }

        // VIP客戶資料
        private Visibility __visVIPPersonButton = Visibility.Collapsed;
        public Visibility VisVIPPersonButton { get { return __visVIPPersonButton; } set { Set(() => VisVIPPersonButton, ref __visVIPPersonButton, value); } }

        private Visibility _VisRollingCentre = Visibility.Collapsed;
        public Visibility VisRollingCentre { get { return _VisRollingCentre; } set { Set(() => VisRollingCentre, ref _VisRollingCentre, value); } }

        private Visibility _VisEditAgentSMSType = Visibility.Collapsed;
        public Visibility VisEditAgentSMSType { get { return _VisEditAgentSMSType; } set { Set(() => VisEditAgentSMSType, ref _VisEditAgentSMSType, value); } }


        //Unlock
        private Visibility __visUnlockAgentAccLockButton = Visibility.Collapsed;
        public Visibility VisUnlockAgentAccLockButton { get { return __visUnlockAgentAccLockButton; } set { Set(() => VisUnlockAgentAccLockButton, ref __visUnlockAgentAccLockButton, value); } }

        private Visibility __visUnlockAgentIVRLockButton = Visibility.Collapsed;
        public Visibility VisUnlockAgentIVRLockButton { get { return __visUnlockAgentIVRLockButton; } set { Set(() => VisUnlockAgentIVRLockButton, ref __visUnlockAgentIVRLockButton, value); } }


        #endregion Button Visibilty

        #region Function

        //R#42157 (OP#15600) 戶口有轉碼月份FILTER錯誤
        //private void __UcCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "wCompNo":
        //        case "SelectedLocation":
        //            UcDataSummaryByPeriodVM_Rolling.CompNo = __UcCompanyVM.wCompNo;
        //            UcDataSummaryByPeriodVM_Rolling.wCageCodeIn = __UcCompanyVM.wCageCodeIn;
        //            UcDataSummaryByPeriodVM_Rolling.LocationGrp = __UcCompanyVM.SelectedLocation.wLocationGrp;
        //            break;

        //        default:
        //            break;
        //    }
        //}

        private void Check_HeaderVis() {
            IsShowAgentRemark = Check_RoleFunction("VIEW", "AGENTREMARK");
            IsShowCustomer = Check_RoleFunction("VIEW", "CUSTOMER");
            IsShowCompAllStatus = Check_RoleFunction("VIEW", "COMPALLSTATUS");
            IsShowPointsStatus = Check_RoleFunction("VIEW", "POINTSSTATUS");
            IsShowCustomerInfo = Check_RoleFunction("VIEW", "SCMCUSTSTATUS");
            IsShowCreditStatus = Check_RoleFunction("VIEW", "CREDITSTATUS");
            IsShowCreditControl = Check_RoleFunction("VIEW", "CREDITCONTROL");
            IsShowLastestWinLoss = Check_RoleFunction("VIEW", "LASTESTWINLOSS");
            IsShowPokerLastestWinLoss = Check_RoleFunction("VIEW", "POKERLASTESTWINLOSS");
            IsShowMemberCard = Check_RoleFunction("VIEW", "MEMBERCARD");
            IsShowSunPosExp = Check_RoleFunction("VIEW", "SUNPOSEXP");
            IsShowRollingAmt = Check_RoleFunction("VIEW", "ROLLINGAMT");
            IsShowAgentDoc = Check_RoleFunction("VIEW", "AGENTDOC");
            IsShowCreditStatus_V2 = Check_RoleFunction("VIEW", "CREDITSTATUS_V2");
            IsShowAgentRelate_OtherData = Check_RoleFunction("VIEW", "AGENTRELATED_OTHERDATA");
            IsShowRemittance = Check_RoleFunction("VIEW", "REMITTANCE");
            IsShowMDBoss = Check_RoleFunction("VIEW", "MDBOSS");
            if (SysInfo.mSysTable.Where(x => x.wItemCode == "IS_ENABLE_CRM_AGENT_CONTRACT" && x.wValue == "Y").Any()) {
                IsShowAgentRelatedDoc = Check_RoleFunction("VIEW", "AGENTRELATEDDOC");
            }
        }

        private void Check_Detail(string DetailTitle) {
            // AuthorizedModel _Authorized = __Authorized;
            __Authorized = null;
            Check_ActionCodeProcess("VIEW", null, DetailTitle, __Authorized);
        }

        private void Show_Detail(string DetailTitle) {
            switch (DetailTitle) {
                //case "AGENTREMARK":
                //  if (!IsShowAgentRemarkDtl) {
                //      Log_UserEnquiry(DetailTitle);
                //      Load_AgentRemark();
                //  }
                //  IsShowAgentRemarkDtl = !IsShowAgentRemarkDtl;
                //  break;
                case "CUSTOMER":
                    if (!IsShowCustomerDtl) {
                        Load_CustLst();
                        //2020-04-28 OP#37040,查數易內Click開相關客人,HIT中黑名單時需要彈出提示 
                        //LoadBlackListInfoByMatchKey(LoginInfo.wCompNo, GetAgentSummaryRt.pAgentCodeIn);
                    }
                    IsShowCustomerDtl = !IsShowCustomerDtl;
                    break;

                case "COMPALLSTATUS":
                    if (!IsShowCompAllStatusDtl) {
                        Load_AgentSummary_CompAll();
                    }
                    IsShowCompAllStatusDtl = !IsShowCompAllStatusDtl;
                    break;

                case "POINTSSTATUS":
                    if (!IsShowPointsStatusDtl) {
                        LoadDLAgentExpCredit();
                        LoadAgentExpCredit();
                        LoadAgentPointExpCredit();
                        LoadPointsStatus();
                    }
                    IsShowPointsStatusDtl = !IsShowPointsStatusDtl;
                    break;

                case "SCMCUSTSTATUS":
                    if (!IsShowCustomerInfoDtl) {
                        Load_CustomerChipTranInfo();
                    }
                    IsShowCustomerInfoDtl = !IsShowCustomerInfoDtl;
                    break;

                case "CREDITSTATUS":
                    if (!IsShowCreditStatusDtl) {
                        Load_UcDataSummaryByPeriodVM_Iou();
                        Load_AgentSummary_CreditInfo();
                    }
                    IsShowCreditStatusDtl = !IsShowCreditStatusDtl;
                    break;

                case "CREDITCONTROL":
                    if (!IsShowCreditControlDtl) {
                        //Load_AgentSummary_ALLIOUTrace();
                        _ALLIOUTrace_UcPagerVM.PageNum = 1;
                    }
                    IsShowCreditControlDtl = !IsShowCreditControlDtl;
                    break;

                case "LASTESTWINLOSS":
                    if (!IsShowLastestWinLossDtl) {
                        //Load_CustWinLossTran();
                        _LastWinLoss_UcPagerVM.PageNum = 1;
                    }
                    IsShowLastestWinLossDtl = !IsShowLastestWinLossDtl;
                    break;
                case "POKERLASTESTWINLOSS":
                    if (!IsShowPokerLastestWinLossDtl) {
                        //Load_CustWinLossTran();
                        _PokerLastWinLoss_UcPagerVM.PageNum = 1;
                    }
                    IsShowPokerLastestWinLossDtl = !IsShowPokerLastestWinLossDtl;
                    break;
                case "MEMBERCARD":
                    if (!IsShowMemberCardDtl) {
                        //Load_AgentCard();
                        _AgentCard_UcPagerVM.PageNum = 1;
                    }
                    IsShowMemberCardDtl = !IsShowMemberCardDtl;
                    break;
                case "SUNPOSEXP":
                    if (!IsShowSunPosExpDtl) {
                        SunPosExp_UcPagerVM.PageNum = 1;
                    }
                    IsShowSunPosExpDtl = !IsShowSunPosExpDtl;
                    break;

                case "ROLLINGAMT":
                    if (!IsShowRollingAmtDtl) {
                        Load_UcDataSummaryByPeriodVM_Rolling();
                        Load_AgentRollingAmt();
                    }
                    IsShowRollingAmtDtl = !IsShowRollingAmtDtl;
                    break;

                case "AGENTDOC":
                    if (!IsShowAgentDocDtl) {
                        Load_AgentDoc();
                    }
                    IsShowAgentDocDtl = !IsShowAgentDocDtl;
                    break;

                case "AGENTRELATEDDOC":
                    if (!IsShowAgentRelatedDocDtl) {
                        Load_AgentRelatedDoc();
                    }
                    IsShowAgentRelatedDocDtl = !IsShowAgentRelatedDocDtl;
                    break;

                case "CREDITSTATUS_V2":
                    if (!IsShowCreditStatus_V2Dtl) {
                        Load_AgentSummary_CreditInfo_V3();
                    }
                    IsShowCreditStatus_V2Dtl = !IsShowCreditStatus_V2Dtl;
                    break;
                case "REMITTANCE":
                    if (!IsShowRemittanceDtl) {
                        Load_RemittanceLabel();
                        _Remittance_UcPagerVM.PageNum = 1;
                    }
                    IsShowRemittanceDtl = !IsShowRemittanceDtl;
                    break;
                case "MDBOSS":
                    if (!IsShowMDBossDtl) {
                        Load_AgentMDBoss(GetAgentSummaryRt.pAgentCodeIn);
                    }
                    IsShowMDBossDtl = !IsShowMDBossDtl;
                    break;




            }
        }

        private void Load_UcDataSummaryByPeriodVM_Iou() {
            UcDataSummaryByPeriodVM_Iou.AgentCodeIn = AgentSummaryData.wAgentCodeIn;
            UcDataSummaryByPeriodVM_Iou.IsShow = true;
        }

        private void Load_UcDataSummaryByPeriodVM_Rolling() {
            UcDataSummaryByPeriodVM_Rolling.UcDateVM.wYear = __UcDateVM.wYear;
            UcDataSummaryByPeriodVM_Rolling.AgentCodeIn = AgentSummaryData.wAgentCodeIn;

            //R#42157 (OP#15600) 戶口有轉碼月份FILTER錯誤
            //UcDataSummaryByPeriodVM_Rolling.CompNo = __UcCompanyVM.wCompNo;
            //UcDataSummaryByPeriodVM_Rolling.wCageCodeIn = __UcCompanyVM.wCageCodeIn;
            //UcDataSummaryByPeriodVM_Rolling.LocationGrp = __UcCompanyVM.SelectedLocation.wLocationGrp;
            UcDataSummaryByPeriodVM_Rolling.IsShow = true;
        }

        private void Raise_CreditInfo() {
            RaisePropertyChanged("CI_SO");
            RaisePropertyChanged("CI_M");
            RaisePropertyChanged("CI_CASINOCREDITAMT");
            RaisePropertyChanged("CI_CREDITAMT");
            RaisePropertyChanged("CI_CREDITAMTU");
            RaisePropertyChanged("CI_CASHTYPECH");
            RaisePropertyChanged("CI_FREEZE");
            RaisePropertyChanged("CI_EXPCREDITAMT");
            RaisePropertyChanged("CI_FOREIGN");
            RaisePropertyChanged("CI_OPERATE");
        }

        private void Pop_Page(object pValue) {
            string _pPage = (pValue as object[])[0].ToString();
            string _pValue = (pValue as object[]).Count() > 1 ? (pValue as object[])[1].ToString() : "";
            object _pRecord = (pValue as object[]).Count() > 2 ? (pValue as object[])[2] : null;

            #region Define GridViewColumn

            var _GridView = new GridView();

            // Template
            //裏面綁定的是wAgentCode_Display
            GridViewColumn _Col_wAgentCode = new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode") as DataTemplate };
            //裏面綁定的是wAgentCode_Display,  但wAgentCodeIn參數為 wAgentCodeIn_Display
            GridViewColumn _Col_wAgentCodeIn_Display = new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCodeIn_Display") as DataTemplate };
            //裏面綁定的是wAgentCode
            GridViewColumn _Col_wAgentCode_wAgentCode = new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode_wAgentCode") as DataTemplate };
            GridViewColumn _Col_wDnAgentCode_wAgentCode = new GridViewColumn { Header = Lang.txtUnderAgent + Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_DnAgentCode") as DataTemplate };
            GridViewColumn _Col_wRefNo = new GridViewColumn { Header = Lang.wRefNo, CellTemplate = Application.Current.FindResource("Template_IOURefNo") as DataTemplate };
            GridViewColumn _Col_wRemark = new GridViewColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };
            GridViewColumn _Col_wResponse = new GridViewColumn { Header = Lang.wResponse, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };

            // Text
            GridViewColumn _Col_wCompName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCompName") };
            GridViewColumn _Col_wCompCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCompCName") };
            GridViewColumn _Col_wCageCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCageCName") };
            GridViewColumn _Col_wAgentCName = new GridViewColumn { Header = Lang.global_txtCName, DisplayMemberBinding = new Binding("wAgentCName") };
            GridViewColumn _Col_wDnAgentCName = new GridViewColumn { Header = Lang.global_txtCName, DisplayMemberBinding = new Binding("wDnAgentCName") };
            GridViewColumn _Col_wBorrower = new GridViewColumn { Header = Lang.global_txtBorrower, DisplayMemberBinding = new Binding("wBorrower") };
            GridViewColumn _Col_wRealCustName = new GridViewColumn { Header = Lang.txtHasRealCustName, DisplayMemberBinding = new Binding("wRealCustName") };
            GridViewColumn _Col_wCreditDay = new GridViewColumn { Header = Lang.txtNumOfDay, DisplayMemberBinding = new Binding("wCreditDay") };
            GridViewColumn _Col_wDaysPassed = new GridViewColumn { Header = Lang.wDaysPassed, DisplayMemberBinding = new Binding("wDaysPassed") };


            DataTemplate _dt = new DataTemplate();
            FrameworkElementFactory factory = new FrameworkElementFactory(typeof(TextBlock));
            factory.SetBinding(TextBlock.TextProperty, new Binding("wDaysLeft"));//the second parameter should be bind
            factory.SetValue(TextBlock.ForegroundProperty, new Binding("wDaysLeft") { Converter = new SmallerRedElseGreenConverter(), ConverterParameter = 0 });
            _dt.VisualTree = factory;
            GridViewColumn _Col_wDaysLeft = new GridViewColumn { Header = Lang.wDaysLeft, CellTemplate = _dt };

            GridViewColumn _Col_wUpdBy = new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("wUpdBy") };
            GridViewColumn _Col_wUpdByCName = new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("wUpdByCName") };
            GridViewColumn _Col_wUpdCName = new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("wUpdCName") };
            GridViewColumn _Col_wRefNo_Text = new GridViewColumn { Header = Lang.wRefNo, DisplayMemberBinding = new Binding("wRefNo") };
            GridViewColumn _Col_wDayIssueInterest = new GridViewColumn { Header = Lang.txtIssueInterestDate, DisplayMemberBinding = new Binding("wDayIssueInterest") };
            GridViewColumn _Col_iouAgentCode = new GridViewColumn { Header = Lang.txtiouAgentCode, DisplayMemberBinding = new Binding("wAgentCode_Display") };
            GridViewColumn _Col_iouAgentName = new GridViewColumn { Header = Lang.txtiouAgentName, DisplayMemberBinding = new Binding("wAgentCName") };
            GridViewColumn _Col_wSite = new GridViewColumn { Header = Lang.txtArea, DisplayMemberBinding = new Binding("wSite") };
            GridViewColumn _Col_wFreezeAgentCode = new GridViewColumn { Header = Lang.global_txtAgent, DisplayMemberBinding = new Binding("wFreezeAgentCode") };
            GridViewColumn _Col_wFreezeAgentCName = new GridViewColumn { Header = Lang.global_txtCName, DisplayMemberBinding = new Binding("wFreezeAgentCName") };
            GridViewColumn _Col_wDepositor = new GridViewColumn { Header = Lang.wDepositor, DisplayMemberBinding = new Binding("wDepositor") };
            GridViewColumn _Col_wCustName = new GridViewColumn { Header = Lang.wCustName, DisplayMemberBinding = new Binding("wCustName") };
            GridViewColumn _Col_wVoucherNo = new GridViewColumn { Header = Lang.wVoucherNo, DisplayMemberBinding = new Binding("wVoucherNo") };
            GridViewColumn _Col_wRoomNo = new GridViewColumn { Header = Lang.wRoomNo, DisplayMemberBinding = new Binding("wRoomNo") };
            GridViewColumn _Col_wExpTypeCode = new GridViewColumn { Header = Lang.wExpTypeCode, DisplayMemberBinding = new Binding("wExpTypeCode") };
            GridViewColumn _Col_wExpDesc = new GridViewColumn { Header = Lang.wExpDesc, DisplayMemberBinding = new Binding("wExpDesc") };
            GridViewColumn _Col_wUnit = new GridViewColumn { Header = Lang.wUnit, DisplayMemberBinding = new Binding("wUnit") };
            GridViewColumn _Col_wRoomCfmCode = new GridViewColumn { Header = Lang.wRoomCfmCode, DisplayMemberBinding = new Binding("wRoomCfmCode") };
            GridViewColumn _Col_wChipCode = new GridViewColumn { Header = Lang.global_txtChip, DisplayMemberBinding = new Binding("wChipCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipCodeOptLst.Options } };
            GridViewColumn _Col_wYearMth = new GridViewColumn { Header = Lang.txtYearMth, DisplayMemberBinding = new Binding("wYearMth") };
            GridViewColumn _Col_wSettleAmt_CurMthEnd_Inst = new GridViewColumn { Header = Lang.txtCurrentSettleAmt_MthEnd_Inst, DisplayMemberBinding = new Binding("wSettleAmt_CurMthEnd_Inst") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };
            GridViewColumn _Col_wExpirePeriod = new GridViewColumn { Header = Lang.wExpirePeriod, DisplayMemberBinding = new Binding("wExpirePeriod") };
            GridViewColumn _Col_wRemark_Instant = new GridViewColumn { Header = Lang.txtMthEndInstantDtl, DisplayMemberBinding = new Binding("wRemark_Instant") };
            GridViewColumn _Col_txtAmount = new GridViewColumn { Header = Lang.wAmount, DisplayMemberBinding = new Binding("wAmount") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };
            GridViewColumn _Col_txtOutstandAmt = new GridViewColumn { Header = Lang.txtOutstandAmt, DisplayMemberBinding = new Binding("wOutstandAmt") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };
            GridViewColumn _Col_wRollTypeCodeCName = new GridViewColumn { Header = Lang.txtRollTypeCode, DisplayMemberBinding = new Binding("wRollTypeCodeCName") };
            GridViewColumn _Col_wGameType = new GridViewColumn { Header = Lang.txtGameType_Poker, DisplayMemberBinding = new Binding("wGameType") };
            GridViewColumn _Col_wHoldYearMth = new GridViewColumn { Header = Lang.wHoldYearMth, DisplayMemberBinding = new Binding("wHoldYearMth"), Width = 100 };

            //DateTime
            GridViewColumn _Col_wCheckOutDateTime = new GridViewColumn { Header = Lang.txtIOUTime, DisplayMemberBinding = new Binding("wCheckOutDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wUpdDt = new GridViewColumn { Header = Lang.wUpdDt, DisplayMemberBinding = new Binding("wUpdDt") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wInterestDate = new GridViewColumn { Header = Lang.wInterestDateTime, DisplayMemberBinding = new Binding("wInterestDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_SettlementDate = new GridViewColumn { Header = Lang.txtSettlementDate, DisplayMemberBinding = new Binding("wCheckOutDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wDate = new GridViewColumn { Header = Lang.global_txtInputDate, DisplayMemberBinding = new Binding("wDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wCurDateTime = new GridViewColumn { Header = Lang.wCurDateTime, DisplayMemberBinding = new Binding("wCurDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wRoomBookDt = new GridViewColumn { Header = Lang.wRoomBookDt, DisplayMemberBinding = new Binding("wRoomBookDt") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wRoomCheckInDt = new GridViewColumn { Header = Lang.wRoomCheckInDt, DisplayMemberBinding = new Binding("wRoomCheckInDt") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wRoomDeptDt = new GridViewColumn { Header = Lang.wRoomDeptDt, DisplayMemberBinding = new Binding("wRoomDeptDt ") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wVoucherDt = new GridViewColumn { Header = Lang.wVoucherDt, DisplayMemberBinding = new Binding("wVoucherDt ") { StringFormat = ConstantString.STR_DATE } };

            // Amount
            GridViewColumn _Col_wCapitalAmt = new GridViewColumn { Header = Lang.wCapitalAmt, DisplayMemberBinding = new Binding("wCapitalAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCapitalAmtHKD = new GridViewColumn { Header = Lang.wCapitalAmtHKD, DisplayMemberBinding = new Binding("wCapitalAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCapitalAmtRatedTo = new GridViewColumn { Header = Lang.txtCapitalAmtRatedTo10K, DisplayMemberBinding = new Binding("wCapitalAmtRatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wForeignCapitalAmt = new GridViewColumn { Header = Lang.wForeignCapitalAmt, DisplayMemberBinding = new Binding("wForeignCapitalAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCreditAmt = new GridViewColumn { Header = Lang.wCreditAmt, DisplayMemberBinding = new Binding("wCreditAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCreditAmtHKD = new GridViewColumn { Header = Lang.wCreditAmtHKD, DisplayMemberBinding = new Binding("wCreditAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCreditAmtRatedTo = new GridViewColumn { Header = Lang.wCreditAmtRatedTo, DisplayMemberBinding = new Binding("wCreditAmtRatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wAmount = new GridViewColumn { Header = Lang.wtxtDiscount + SelectedCurrencyCHINESE + Lang.txtIOU10k, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wPendingAmount = new GridViewColumn { Header = Lang.wtxtDiscount + SelectedCurrencyCHINESE + Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOutstanding = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOutstanding_TextAmt = new GridViewColumn { Header = Lang.global_txtAmount10k, DisplayMemberBinding = new Binding("wOutstanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wRealDeduction = new GridViewColumn { Header = Lang.wDeduct_10K, DisplayMemberBinding = new Binding("wRealDeduction") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wRealOutStanding = new GridViewColumn { Header = Lang.wRealOutStanding_10K, DisplayMemberBinding = new Binding("wRealOutStanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wMthInterestAmt = new GridViewColumn { Header = Lang.wMthInterestAmt, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wFreezeAmt = new GridViewColumn { Header = Lang.wFreezeAmt, DisplayMemberBinding = new Binding("wOutstanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wFreezeAmtOrg = new GridViewColumn { Header = Lang.txtFreezeAmtOrg10K, DisplayMemberBinding = new Binding("wOutstanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wFreezeRatedAmt = new GridViewColumn { Header = Lang.txtRatedIOUFreeze10K, DisplayMemberBinding = new Binding("wOutstandingRateTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wConfrimInterestAmount = new GridViewColumn { Header = Lang.txtInterest, DisplayMemberBinding = new Binding("wConfrimInterestAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wConfrimPoint = new GridViewColumn { Header = Lang.wConfirmPoint, DisplayMemberBinding = new Binding("wConfrimPoint") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wRollingAmt = new GridViewColumn { Header = Lang.wRollingAmt, DisplayMemberBinding = new Binding("wRollingAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCashChip = new GridViewColumn { Header = Lang.wCashChip_Tenk, DisplayMemberBinding = new Binding("wCashChip") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wGrpTotAmt_Cash = new GridViewColumn { Header = Lang.wCashChip_ToNew_Tenk, DisplayMemberBinding = new Binding("wGrpTotAmt_Cash") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wNNChip = new GridViewColumn { Header = Lang.wNNChip10k, DisplayMemberBinding = new Binding("wNNChip") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wTotalAmount = new GridViewColumn { Header = Lang.wTotalAmount10k, DisplayMemberBinding = new Binding("wTotalAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wAmount_CashChip = new GridViewColumn { Header = Lang.wCashChip_Tenk, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wGrpTotAmt = new GridViewColumn { Header = Lang.wTotalAmount10k, DisplayMemberBinding = new Binding("wGrpTotAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wAmount_Total = new GridViewColumn { Header = Lang.wSumAmount, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wAmountHKD_Total = new GridViewColumn { Header = Lang.wSumAmountHKD, DisplayMemberBinding = new Binding("wAmountHKD") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wRoomExpAmt = new GridViewColumn { Header = Lang.wRoomExpAmt, DisplayMemberBinding = new Binding("wRoomExpAmt") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wPrice = new GridViewColumn { Header = Lang.wPrice, DisplayMemberBinding = new Binding("wPrice") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wCashRollS = new GridViewColumn { Header = Lang.wCashRollS_10k, DisplayMemberBinding = new Binding("wCashRollS") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCashRollC = new GridViewColumn { Header = Lang.wCashRollC_10k, DisplayMemberBinding = new Binding("wCashRollC") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOURoll = new GridViewColumn { Header = Lang.wIOURoll_10k, DisplayMemberBinding = new Binding("wIOURoll") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCIOURoll = new GridViewColumn { Header = Lang.wCIOURoll_10k, DisplayMemberBinding = new Binding("wCIOURoll") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wTotRollAmt = new GridViewColumn { Header = Lang.wTotRollAmt_10k, DisplayMemberBinding = new Binding("wTotRollAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wDailyBal = new GridViewColumn { Header = Lang.wDailyBal, DisplayMemberBinding = new Binding("wDailyBal") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wMthBal = new GridViewColumn { Header = Lang.wMthBal, DisplayMemberBinding = new Binding("wMthBal") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCageDailyBal = new GridViewColumn { Header = Lang.wCageDailyBal, DisplayMemberBinding = new Binding("wCageDailyBal") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCageMthBal = new GridViewColumn { Header = Lang.wCageMthBal, DisplayMemberBinding = new Binding("wCageMthBal") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wPendingAmount_wPendingAmount = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wPendingAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOutstandAmt = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstandAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOutstandAmtHKD = new GridViewColumn { Header = Lang.wOutstandAmountHKD, DisplayMemberBinding = new Binding("wOutstandAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wMthInterestAmt_V2 = new GridViewColumn { Header = Lang.wMthInterestAmt, DisplayMemberBinding = new Binding("wMthInterestAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOutstanding_V2 = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstanding_Sum") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wRealOutStanding_V2 = new GridViewColumn { Header = Lang.wRealOutStanding_10K, DisplayMemberBinding = new Binding("wRealOutstanding_Sum") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wOutstanding_V2_OD = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstanding_OD_Sum") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wRealOutStanding_V2_OD = new GridViewColumn { Header = Lang.wRealOutStanding_10K, DisplayMemberBinding = new Binding("wRealOutstanding_OD_Sum") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wOutstanding_V2_NS = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstanding_NSettle") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOutstanding_V2_Store = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstanding_Store") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wHoldIOUAmount = new GridViewColumn { Header = Lang.wHoldIOUAmount_10K_V2, DisplayMemberBinding = new Binding("wHoldIOUAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wHoldIOUOutstanding = new GridViewColumn { Header = Lang.wHoldIOUOutstanding_10K_V2, DisplayMemberBinding = new Binding("wHoldIOUOutstanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wHoldIOUAmountDiff = new GridViewColumn { Header = Lang.wHoldIOUAmountDiff_10K_V2, DisplayMemberBinding = new Binding("wHoldIOUAmountDiff") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wHoldIOUOutstandingDiff = new GridViewColumn { Header = Lang.wHoldIOUOutstandingDiff_10K_V2, DisplayMemberBinding = new Binding("wHoldIOUOutstandingDiff") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            //Type
            GridViewColumn _Col_wIOUType = new GridViewColumn { Header = Lang.global_txtTypeCode, DisplayMemberBinding = new Binding("wIOUType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.IOUTypeLst.Options } };
            GridViewColumn _Col_wCurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_wToCurrCode = new GridViewColumn { Header = Lang.global_txtExchangeCurrCode, DisplayMemberBinding = new Binding("wToCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_wCurCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_wTranType_Chip = new GridViewColumn { Header = Lang.wType, DisplayMemberBinding = new Binding("wTranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipTranTypeLst.Options } };
            GridViewColumn _Col_wTranType_IOU = new GridViewColumn { Header = Lang.global_txtTypeCode, DisplayMemberBinding = new Binding("wTranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.IOUTranTypeLst.Options_IOU } };
            GridViewColumn _Col_wMType = new GridViewColumn { Header = Lang.global_txtTypeCode, DisplayMemberBinding = new Binding("wMType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.AgentSummaryMTypeLst.Options } };
            GridViewColumn _Col_wOrgCurrCode = new GridViewColumn { Header = Lang.txtOrgCurr, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };

            //集團
            GridViewColumn _Col_wBAmount = new GridViewColumn { Header = Lang.wBAmount_10k, DisplayMemberBinding = new Binding("wBAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wBChip_Win = new GridViewColumn { Header = Lang.global_txtChipWin, DisplayMemberBinding = new Binding("wBChip_Win") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wBChip_Store = new GridViewColumn { Header = Lang.typeChip_StoreC, DisplayMemberBinding = new Binding("wBChip_Store") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wBAmountHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wBAmountHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wHoldChipAmt = new GridViewColumn { Header = Lang.global_txtHoldChipAmt10K, DisplayMemberBinding = new Binding("wHoldChipAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wHoldChipAmtHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wHoldChipAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wBChip_Active = new GridViewColumn { Header = Lang.txtBChipWin, DisplayMemberBinding = new Binding("wBChip_Win") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wBChip_NotActive = new GridViewColumn { Header = Lang.txtBChipStore, DisplayMemberBinding = new Binding("wBChip_Store") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wChip_Discount = new GridViewColumn { Header = Lang.txtDiscountChip, DisplayMemberBinding = new Binding("wBChip_Discount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wChip_DiscountHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wBChip_DiscountHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            //還款方案
            GridViewColumn _Col_wIOUNonOutstandingExpire = new GridViewColumn { Header = Lang.wIOUNonOutstandingExpire, DisplayMemberBinding = new Binding("wIOUNonOutstandingExpire") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUOutstandingExpire = new GridViewColumn { Header = Lang.wIOUOutstandingExpire, DisplayMemberBinding = new Binding("wIOUOutstandingExpire") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOperationNonOutstandingExpire = new GridViewColumn { Header = Lang.wOperationNonOutstandingExpire, DisplayMemberBinding = new Binding("wOperationNonOutstandingExpire") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOperationOutstandingExpire = new GridViewColumn { Header = Lang.wOperationOutstandingExpire, DisplayMemberBinding = new Binding("wOperationOutstandingExpire") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wForeignNonOutstandingExpire = new GridViewColumn { Header = Lang.wForeignNonOutstandingExpire, DisplayMemberBinding = new Binding("wForeignNonOutstandingExpire") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wForeignOutstandingExpire = new GridViewColumn { Header = Lang.wForeignOutstandingExpire, DisplayMemberBinding = new Binding("wForeignOutstandingExpire") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wLastContactDate = new GridViewColumn { Header = "", CellTemplate = Application.Current.FindResource("Template_PaymentSolution_Date") as DataTemplate };
            GridViewColumn _Col_wDayPassed = new GridViewColumn { Header = Lang.txtDayPassed, DisplayMemberBinding = new Binding("wDayPassed") };

            //PopCS_CA_Rolling
            GridViewColumn _Col_wRollAmt = new GridViewColumn { Header = Lang.wRollingAmt, DisplayMemberBinding = new Binding("wRolling") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wRollAmtHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wRollingHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            //PopCS_CA_ChipTranI
            GridViewColumn _Col_wIAmount = new GridViewColumn { Header = Lang.wCashChip_Tenk, DisplayMemberBinding = new Binding("wIAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIAmountHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wIAmountHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            //PopCS_CI_M_Amount
            GridViewColumn _Col_wMthInterest = new GridViewColumn { Header = Lang.wMthInterestAmt, DisplayMemberBinding = new Binding("wMthInterestAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wMthInterestAmtHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wMthInterestAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wMthInterestAmtRatedTo = new GridViewColumn { Header = Lang.wMthInterestAmtRatedTo10K, DisplayMemberBinding = new Binding("wMthInterestAmtRatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            //PopupGetAgentComm, PopupGetAgentSharePoint, PopupGetAgentNonSharePoint
            GridViewColumn _Col_wCommRate = new GridViewColumn { Header = Lang.wCommRate, DisplayMemberBinding = new Binding("wCommRate") };
            GridViewColumn _Col_wDrinkRate = new GridViewColumn { Header = Lang.wDrinkRate, DisplayMemberBinding = new Binding("wDrinkRate") };
            GridViewColumn _Col_wRollingOrg = new GridViewColumn { Header = Lang.wRolling, DisplayMemberBinding = new Binding("wRollingOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wCommOrg = new GridViewColumn { Header = Lang.wComm, DisplayMemberBinding = new Binding("wCommOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wDrinkShareOrg = new GridViewColumn { Header = Lang.wDrinkShare, DisplayMemberBinding = new Binding("wDrinkShareOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wDrinkNonShareOrg = new GridViewColumn { Header = Lang.wDrinkNonShare, DisplayMemberBinding = new Binding("wDrinkNonShareOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridViewColumn _Col_wDrinkGrpStr = new GridViewColumn { Header = Lang.wDrinkGrp, DisplayMemberBinding = new Binding("wDrinkGrpStr") };
            GridViewColumn _Col_wIsLocalCapitalStr = new GridViewColumn { Header = Lang.wIsLocalCapital, DisplayMemberBinding = new Binding("wIsLocalCapitalStr") };

            //罰息
            GridViewColumn _Col_wPenaltyDays = new GridViewColumn { Header = Lang.wPenaltyDay, DisplayMemberBinding = new Binding("wPenaltyDays") { Converter = new ProperDecimalConverter(), ConverterParameter = "N0" } };
            GridViewColumn _Col_wPenaltyRate = new GridViewColumn { Header = Lang.wPenaltyRate, DisplayMemberBinding = new Binding("wPenaltyRate") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };

            GridViewColumn _Col_wInAmt = new GridViewColumn { Header = Lang.global_txtPenaltyAmt10K, DisplayMemberBinding = new Binding("wInAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wInAmt_RatedTo = new GridViewColumn { Header = Lang.global_txtPenaltyAmt10K_RatedTo, DisplayMemberBinding = new Binding("wInAmt_RatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wIOUPenalty = new GridViewColumn { Header = Lang.txtIOUPenaltyAmt10K, DisplayMemberBinding = new Binding("wIOUPenalty") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUPenalty_RatedTo = new GridViewColumn { Header = Lang.txtIOUPenaltyAmt10K_RatedTo, DisplayMemberBinding = new Binding("wIOUPenalty_RatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wPenaltyStartDate = new GridViewColumn { Header = Lang.txtPenaltyDate, DisplayMemberBinding = new Binding("wPenaltyStartDate") { StringFormat = ConstantString.STR_DATE } };

            GridViewColumn _Col_wBFRemain = new GridViewColumn { Header = Lang.txtOutstandAmt10K, DisplayMemberBinding = new Binding("wBFRemain") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wBFRemain_RatedTo = new GridViewColumn { Header = Lang.txtOutstandAmt10K_RatedTo, DisplayMemberBinding = new Binding("wBFRemain_RatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wRtnAmt = new GridViewColumn { Header = Lang.txtRtnAmt10K, DisplayMemberBinding = new Binding("wRtnAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wRtnAmt_RatedTo = new GridViewColumn { Header = Lang.txtRtnAmt10K_RatedTo, DisplayMemberBinding = new Binding("wRtnAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wRtnDate = new GridViewColumn { Header = Lang.wRtnDate, DisplayMemberBinding = new Binding("wRtnDate") { StringFormat = ConstantString.STR_DATE } };

            GridViewColumn _Col_txtwRemainPenalty = new GridViewColumn { Header = Lang.wRemainPenalty, DisplayMemberBinding = new Binding("wOutstandAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_txtwRemainPenalty_RatedTo = new GridViewColumn { Header = Lang.txtShowRemainPenalty_RatedTo, DisplayMemberBinding = new Binding("wOutstandAmt_RatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            //OP#38950 個人借貸Popup
            GridViewColumn _Col_wIOUPenalty_CH_ExpiryDate = new GridViewColumn { Header = Lang.wIOUPenalty_CH_ExpiryDate, DisplayMemberBinding = new Binding("wIOUPenalty_CH_ExpiryDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wBorrowerDate_CH = new GridViewColumn { Header = Lang.txtBorrowerDate_CH, DisplayMemberBinding = new Binding("wBorrowerDate") { StringFormat = ConstantString.STR_DATE } };

            //PopupAgentExpCredit
            GridViewColumn _Col_wExpAgentCode = new GridViewColumn { Header = Lang.mAgentCode, CellTemplate = Application.Current.FindResource("Template_AgentCode_wAgentCode") as DataTemplate };
            GridViewColumn _Col_wExpCreditAmt = new GridViewColumn { Header = Lang.txtExpCreditAmt, DisplayMemberBinding = new Binding("wExpCreditAmtString") };
            GridViewColumn _Col_wExpUnlimtedCredit = new GridViewColumn { Header = Lang.txtExpUnlimitedCredit, DisplayMemberBinding = new Binding("wUnlimitedCredit") };

            //SCM客人概況
            GridViewColumn _Col_wTelbCustomerID = new GridViewColumn { Header = Lang.wTelbLoginID, DisplayMemberBinding = new Binding("wTelbCustomerID") };
            GridViewColumn _Col_wTelBChip = new GridViewColumn { Header = Lang.txtTotCustCashChip, DisplayMemberBinding = new Binding("wTelBChip") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCustWallet = new GridViewColumn { Header = Lang.txtTotCustWallet, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            //修改明細
            GridViewColumn _Col_AgentCode_Display = new GridViewColumn { Header = Lang.mAgentCode, DisplayMemberBinding = new Binding("wAgentCode_Display") };
            GridViewColumn _Col_wCName = new GridViewColumn { Header = Lang.txtAgentName, DisplayMemberBinding = new Binding("wCName") };
            GridViewColumn _Col_wAccountType = new GridViewColumn { Header = Lang.global_txtAgentLevelAndType, DisplayMemberBinding = new Binding("wAccountType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.AgentAccountTypeLst.Options_All } };
            GridViewColumn _Col_wDealCName = new GridViewColumn { Header = Lang.global_txtAgentStaffName, DisplayMemberBinding = new Binding("wDealCName") };
            GridViewColumn _Col_wPlayRatio = new GridViewColumn { Header = Lang.global_txtPercentageSign, DisplayMemberBinding = new Binding("wPlayRatio") { StringFormat = ConstantString.STR_PERCENT_FORMAT_SHORT } };
            GridViewColumn _Col_wCapitalRemark = new GridViewColumn { Header = Lang.global_txtCapitalRemark, DisplayMemberBinding = new Binding("wCapitalRemark") };
            GridViewColumn _Col_wLeaveRemark = new GridViewColumn { Header = Lang.global_txtLeaveRemark, DisplayMemberBinding = new Binding("wLeaveRemark") };
            GridViewColumn _Col_wCustRemark = new GridViewColumn { Header = Lang.global_txtRemark, DisplayMemberBinding = new Binding("wCustRemark") };
            GridViewColumn _Col_wLikeRemark = new GridViewColumn { Header = Lang.wCustRemark, DisplayMemberBinding = new Binding("wLikeRemark") };
            GridViewColumn _Col_wRealStartTime = new GridViewColumn { Header = Lang.global_txtStartTime, DisplayMemberBinding = new Binding("wRealStartTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wRealEndTime = new GridViewColumn { Header = Lang.global_txtEndTime, DisplayMemberBinding = new Binding("wRealEndTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wWinLossAmt = new GridViewColumn { Header = Lang.global_txtWinLoss10k, DisplayMemberBinding = new Binding("wWinLossAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wPlayType = new GridViewColumn { Header = Lang.global_txtBettingMethod, DisplayMemberBinding = new Binding("wPlayType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.WinLossPlayTypeList.Options } };
            GridViewColumn _Col_wRefNoBPlay = new GridViewColumn { Header = Lang.global_txtBPlayRefNo2, DisplayMemberBinding = new Binding("wRefNoBPlay") };
            GridViewColumn _Col_wTopAmt = new GridViewColumn { Header = Lang.global_txtCapLimitAmt, DisplayMemberBinding = new Binding("wTopAmt") };

            //PopCustWinLossChange
            GridViewColumn _Col_PopAgentCode_Old = new GridViewColumn { Header = Lang.mAgent, DisplayMemberBinding = new Binding("wAgentCode_Old") };
            GridViewColumn _Col_PopCName = new GridViewColumn { Header = Lang.txtCustName, DisplayMemberBinding = new Binding("wCName") };
            GridViewColumn _Col_PopWinLossChange = new GridViewColumn { Header = Lang.global_txtShowAgentSummaryWinLoss, DisplayMemberBinding = new Binding("wWinLossAmt") };
            GridViewColumn _Col_PopUpdDt = new GridViewColumn { Header = Lang.txtLastUpdDateTimeTitle, DisplayMemberBinding = new Binding("wUpdDt") };
            GridViewColumn _Col_PopUpdByCName = new GridViewColumn { Header = Lang.global_txtActionCode, DisplayMemberBinding = new Binding("wUpdByCName") };

            //GetAgentSummaryCredit_UpLvl_V3
            GridViewColumn _Col_wAmountOrg = new GridViewColumn { Header = Lang.OriginalBorrowAmount, DisplayMemberBinding = new Binding("wAmountOrg") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOutstandingOrg = new GridViewColumn { Header = Lang.OriginalOutstanding, DisplayMemberBinding = new Binding("wOutstandingOrg") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            //PopGetExpTranByAgentCage_Int
            GridViewColumn _Col_wAmount_Exp = new GridViewColumn { Header = Lang.wAmount, DisplayMemberBinding = new Binding("wAmount") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };
            GridViewColumn _Col_wAmountHKD = new GridViewColumn { Header = Lang.txtAmountToHKD, DisplayMemberBinding = new Binding("wAmountHKD") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };

            // R#48167，資料來源
            GridViewColumn _Col_wExpGroup = new GridViewColumn { Header = Lang.wExpGroup, DisplayMemberBinding = new Binding("wExpGroup") };

            //OP#40412,R#7033, 積分概況優化-消費來源 @2021-02-19
            GridViewColumn _Col_wExpGroup_eExpTran = new GridViewColumn { Header = (Lang.mExpense + Lang.wChannel), DisplayMemberBinding = new Binding("wExpGroup") };

            #endregion Define GridViewColumn

            #region Grid Template

            switch (_pPage) {
                case "PopGetExpTranByAgentCage_Int":
                case "PopGetExpTranByAgentCage_Ext":
                    _GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCurCode);
                    _GridView.Columns.Add(_Col_wAmount_Exp);
                    _GridView.Columns.Add(_Col_wAmountHKD);
                    break;
                case "PopGetSunPosExpTranSummaryByAgentCage_Int":
                case "PopGetSunPosExpTranSummaryByAgentCage_Ext":
                    _GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCurCode);
                    _GridView.Columns.Add(_Col_wAmount_Exp);
                    _GridView.Columns.Add(_Col_wAmountHKD);
                    break;

                case "PopCredit_Summary_UpLv":
                case "PopCS_TtlOutstanding":
                case "PopCS_TtlExpireOutstanding":
                    _GridView.Columns.Add(_Col_wCompName);
                    _GridView.Columns.Add(_Col_wCageCName);
                    if (_pPage == "PopCS_TtlOutstanding" || _pPage == "PopCS_TtlExpireOutstanding") {
                        _GridView.Columns.Add(_Col_wAgentCodeIn_Display);
                    } else {
                        _GridView.Columns.Add(_Col_wAgentCode);
                    }
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wCheckOutDateTime);
                    _GridView.Columns.Add(_Col_wBorrower);
                    _GridView.Columns.Add(_Col_wRefNo);

                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wAmountOrg);
                    _GridView.Columns.Add(_Col_wOutstandingOrg);

                    _GridView.Columns.Add(_Col_wIOUType);
                    _GridView.Columns.Add(_Col_wOutstanding);
                    _GridView.Columns.Add(_Col_wRealDeduction);
                    _GridView.Columns.Add(_Col_wRealOutStanding);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wCreditDay);
                    _GridView.Columns.Add(_Col_wDaysPassed);
                    _GridView.Columns.Add(_Col_wDaysLeft);
                    _GridView.Columns.Add(_Col_wUpdBy);
                    break;

                case "PopTotCustCashChip":
                    _GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wTelbCustomerID);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wTelBChip);
                    break;

                case "PopTotCustWallet":
                    _GridView.Columns.Add(_Col_wTelbCustomerID);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wCustWallet);
                    break;

                case "PopCS_TtlSettleStatusOutstanding":
                    _GridView.Columns.Add(_Col_wCompName);
                    // _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCodeIn_Display);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wCheckOutDateTime);
                    _GridView.Columns.Add(_Col_wBorrower);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wIOUType);
                    _GridView.Columns.Add(_Col_wOutstanding);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wUpdBy);
                    break;

                case "PopCS_TtlIOUStore":
                    _GridView.Columns.Add(_Col_wCompName);
                    _GridView.Columns.Add(_Col_wAgentCodeIn_Display);
                    //_GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wCheckOutDateTime);
                    _GridView.Columns.Add(_Col_wBorrower);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wIOUType);
                    _GridView.Columns.Add(_Col_wOutstanding_TextAmt);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wUpdBy);
                    break;

                case "PopCS_CI_SO_Amount":
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wCapitalAmt);
                    _GridView.Columns.Add(_Col_wForeignCapitalAmt);
                    _GridView.Columns.Add(_Col_wToCurrCode);
                    _GridView.Columns.Add(_Col_wCapitalAmtRatedTo);
                    break;
                case "PopCS_CI_M_Amount":
                    #region
                    //_GridView.Columns.Add(_Col_wCompCName);
                    //_GridView.Columns.Add(_Col_wAgentCode);
                    //_GridView.Columns.Add(_Col_wRefNo_Text);
                    //_GridView.Columns.Add(_Col_wAgentCName);
                    //_GridView.Columns.Add(_Col_wDayIssueInterest);
                    //_GridView.Columns.Add(_Col_wCurrCode);
                    //_GridView.Columns.Add(_Col_wMthInterestAmt);
                    //_GridView.Columns.Add(_Col_wRemark);
                    //_GridView.Columns.Add(_Col_wUpdDt);
                    //_GridView.Columns.Add(_Col_wUpdByCName);
                    #endregion Grid Template

                    //_GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wMthInterest);
                    _GridView.Columns.Add(_Col_wToCurrCode);
                    _GridView.Columns.Add(_Col_wMthInterestAmtRatedTo);
                    break;

                case "PopCS_CI_CREDITAMT_Amount":
                case "PopCS_CI_CREDITAMT_CapitalAmt":
                case "PopCS_CI_POKER_Amt":
                case "PopCS_CI_POKERPROS_Amt":
                case "PopCS_CI_CashLoan_Amt":
                case "Dev_PopCS_CI_Credit_Amount_Foreign":
                case "Dev_PopCS_CI_Credit_Amount_Yellow":
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wCreditAmt);
                    _GridView.Columns.Add(_Col_wToCurrCode);
                    _GridView.Columns.Add(_Col_wCreditAmtRatedTo);
                    break;

                case "PopCS_CI_FREEZE_Amount":
                case "PopCS_CI_FREEZE_Amount_p":
                    _GridView.Columns.Add(_Col_iouAgentCode);
                    _GridView.Columns.Add(_Col_iouAgentName);
                    _GridView.Columns.Add(_Col_wFreezeAgentCode);
                    _GridView.Columns.Add(_Col_wFreezeAgentCName);
                    _GridView.Columns.Add(_Col_wFreezeAmt);
                    _GridView.Columns.Add(_Col_wRefNo);
                    break;

                case "PopCS_CI_EXPCREDITAMT_Amount_p":
                    _GridView.Columns.Add(_Col_wInterestDate);
                    _GridView.Columns.Add(_Col_wConfrimInterestAmount);
                    _GridView.Columns.Add(_Col_wConfrimPoint);
                    break;

                case "PopCS_CI_SO_IOUNotExpired":
                case "PopCS_CI_SO_IOUNotExpired_p":
                case "PopCS_CI_CREDITAMTU_IOUNotExpired":
                case "PopCS_CI_CREDITAMTU_IOUNotExpired_p":
                case "PopCS_CI_CASHTYPECH_IOUNotExpired":
                case "PopCS_CI_SO_IOUExpired":
                case "PopCS_CI_SO_IOUExpired_p":
                case "PopCS_CI_CREDITAMTU_IOUExpired":
                case "PopCS_CI_CREDITAMTU_IOUExpired_p":
                case "PopCS_CI_CASHTYPECH_IOUExpired":
                case "PopCS_CI_SO_IOU":
                case "PopCS_CI_SO_IOU_p":
                case "PopCS_CI_CREDITAMTU_IOU":
                case "PopCS_CI_CREDITAMTU_IOU_p":
                case "PopCS_CI_CASHTYPECH_IOU":
                    _GridView.Columns.Add(_Col_wCompName);
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wCheckOutDateTime);
                    _GridView.Columns.Add(_Col_wBorrower);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wAmount);
                    _GridView.Columns.Add(_Col_wPendingAmount);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wCreditDay);
                    _GridView.Columns.Add(_Col_wDaysPassed);
                    _GridView.Columns.Add(_Col_wDaysLeft);
                    _GridView.Columns.Add(_Col_wUpdBy);
                    break;

                case "PopCS_CI_FOREIGN_IOUNotExpired":
                case "PopCS_CI_FOREIGN_IOUNotExpired_p":
                case "PopCS_CI_OPERATE_IOUNotExpired":
                case "PopCS_CI_OPERATE_IOUNotExpired_p":
                case "PopCS_CI_FOREIGN_IOUExpired":
                case "PopCS_CI_FOREIGN_IOUExpired_p":
                case "PopCS_CI_FOREIGN_IOUExpired_Loan":
                case "PopCS_CI_FOREIGN_IOUExpired_Loan_p":
                case "PopCS_CI_OPERATE_IOUExpired":
                case "PopCS_CI_OPERATE_IOUExpired_p":
                case "PopCS_CI_OPERATE_IOUExpired_Loan":
                case "PopCS_CI_OPERATE_IOUExpired_Loan_p":
                case "PopCS_CI_FOREIGN_IOU":
                case "PopCS_CI_FOREIGN_IOU_p":
                case "PopCS_CI_FOREIGN_IOU_Loan":
                case "PopCS_CI_FOREIGN_IOU_Loan_p":
                case "PopCS_CI_FOREIGN_IOU_Store":
                case "PopCS_CI_FOREIGN_IOU_Store_p":
                case "PopCS_CI_FOREIGN_IOU_NSettle":
                case "PopCS_CI_FOREIGN_IOU_NSettle_p":
                case "PopCS_CI_OPERATE_IOU":
                case "PopCS_CI_OPERATE_IOU_p":
                case "PopCS_CI_OPERATE_IOU_Loan":
                case "PopCS_CI_OPERATE_IOU_Loan_p":
                case "PopCS_CI_OPERATE_IOU_Store":
                case "PopCS_CI_OPERATE_IOU_Store_p":
                case "PopCS_CI_OPERATE_IOU_NSettle":
                case "PopCS_CI_OPERATE_IOU_NSettle_p":
                    _GridView.Columns.Add(_Col_wCompName);
                    _GridView.Columns.Add(_Col_wSite);
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_SettlementDate);
                    _GridView.Columns.Add(_Col_wBorrower);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wAmount);
                    _GridView.Columns.Add(_Col_wPendingAmount);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wCreditDay);
                    _GridView.Columns.Add(_Col_wDaysPassed);
                    _GridView.Columns.Add(_Col_wDaysLeft);
                    _GridView.Columns.Add(_Col_wIOUType);
                    _GridView.Columns.Add(_Col_wUpdBy);
                    break;

                case "PopGetAgentSummary_RollingAmtDtl":
                    _GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wRollingAmt);
                    break;
                //CompAllStatus 集團概況
                case "PopCS_CA_ChipTranB":

                    #region old

                    //_GridView.Columns.Add(_Col_wCompCName);
                    //_GridView.Columns.Add(_Col_wCurDateTime);
                    //_GridView.Columns.Add(_Col_wDepositor);
                    //_GridView.Columns.Add(_Col_wTranType_Chip);
                    //_GridView.Columns.Add(_Col_wCurrCode);
                    //_GridView.Columns.Add(_Col_wCashChip);
                    //_GridView.Columns.Add(_Col_wGrpTotAmt_Cash);
                    //_GridView.Columns.Add(_Col_wRemark);
                    //_GridView.Columns.Add(_Col_wDate);
                    //_GridView.Columns.Add(_Col_wUpdByCName);

                    #endregion old

                    //_GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wBChip_Active);
                    _GridView.Columns.Add(_Col_wBChip_NotActive);
                    //_GridView.Columns.Add(_Col_wBAmount);
                    break;
                case "PopCS_CA_Chip_Discount":

                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wChip_Discount);
                    break;
                case "PopCustWinLossChange":

                    _GridView.Columns.Add(_Col_PopAgentCode_Old);
                    _GridView.Columns.Add(_Col_PopCName);
                    _GridView.Columns.Add(_Col_PopWinLossChange);
                    _GridView.Columns.Add(_Col_PopUpdDt);
                    _GridView.Columns.Add(_Col_PopUpdByCName);


                    break;
                case "PopCS_CA_ChipTranI":
                    #region Old
                    //_GridView.Columns.Add(_Col_wCompCName);
                    //_GridView.Columns.Add(_Col_wCurDateTime);
                    //_GridView.Columns.Add(_Col_wRefNo_Text);
                    //_GridView.Columns.Add(_Col_wDepositor);
                    //_GridView.Columns.Add(_Col_wTranType_Chip);
                    //_GridView.Columns.Add(_Col_wCurrCode);
                    //_GridView.Columns.Add(_Col_wCashChip);
                    //_GridView.Columns.Add(_Col_wRemark);
                    //_GridView.Columns.Add(_Col_wDate);
                    //_GridView.Columns.Add(_Col_wUpdByCName);
                    #endregion Old

                    //_GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wIAmount);
                    break;

                case "PopCS_CA_IOUPenalty":
                    _GridView.Columns.Add(_Col_wMType);
                    //_GridView.Columns.Add(_Col_wCurrCode);
                    //_GridView.Columns.Add(_Col_wOutstandAmt);
                    _GridView.Columns.Add(_Col_wOutstandAmtHKD);
                    break;

                case "PopCS_CA_HoldChipAmt":
                    //_GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wHoldChipAmt);
                    //Old
                    //_GridView.Columns.Add(_Col_wCompCName);
                    //_GridView.Columns.Add(_Col_wCurDateTime);
                    //_GridView.Columns.Add(_Col_wAgentCode);
                    //_GridView.Columns.Add(_Col_wAgentCName);
                    //_GridView.Columns.Add(_Col_wRefNo_Text);
                    //_GridView.Columns.Add(_Col_wDepositor);
                    //_GridView.Columns.Add(_Col_wTranType_Chip);
                    //_GridView.Columns.Add(_Col_wCurrCode);
                    //_GridView.Columns.Add(_Col_wAmount_CashChip);
                    ////if (!string.IsNullOrEmpty(((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode))
                    ////    _GridView.Columns.Add(_Col_wGrpTotAmt);
                    //_GridView.Columns.Add(_Col_wRemark);
                    //_GridView.Columns.Add(_Col_wDate);
                    //_GridView.Columns.Add(_Col_wUpdByCName);
                    break;

                case "PopCS_CA_IOU":
                case "PopCS_CA_IOU_P":
                    //_GridView.Columns.Add(_Col_wCompName);
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wAgentCode_wAgentCode);
                    _GridView.Columns.Add(_Col_wHoldYearMth);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wCurDateTime);
                    _GridView.Columns.Add(_Col_wBorrower);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wAmount);
                    _GridView.Columns.Add(_Col_wOutstanding);
                    // _GridView.Columns.Add(_Col_wPendingAmount_wPendingAmount);
                    _GridView.Columns.Add(_Col_wIOUType);
                    _GridView.Columns.Add(_Col_wCreditDay);
                    _GridView.Columns.Add(_Col_wDaysPassed);
                    _GridView.Columns.Add(_Col_wDaysLeft);
                    _GridView.Columns.Add(_Col_wRemark);
                    // _GridView.Columns.Add(_Col_wUpdByCName);
                    _GridView.Columns.Add(_Col_wUpdBy);
                    break;

                case "PopCS_CA_Exp":
                    //_GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wDate);
                    _GridView.Columns.Add(_Col_wCurDateTime);
                    _GridView.Columns.Add(_Col_wCustName);
                    _GridView.Columns.Add(_Col_wVoucherNo);
                    _GridView.Columns.Add(_Col_wRoomNo);
                    _GridView.Columns.Add(_Col_wExpTypeCode);
                    _GridView.Columns.Add(_Col_wExpDesc);
                    _GridView.Columns.Add(_Col_wUnit);
                    //_GridView.Columns.Add(_Col_wCurrCode);
                    //_Col_wCurCode
                    _GridView.Columns.Add(_Col_wCurCode);
                    _GridView.Columns.Add(_Col_wPrice);
                    _GridView.Columns.Add(_Col_wAmount_Total);
                    _GridView.Columns.Add(_Col_wRoomExpAmt);
                    _GridView.Columns.Add(_Col_wRoomBookDt);
                    _GridView.Columns.Add(_Col_wRoomCheckInDt);
                    _GridView.Columns.Add(_Col_wRoomDeptDt);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wRoomCfmCode);
                    _GridView.Columns.Add(_Col_wVoucherDt);
                    break;

                case "PopCS_CA_Rolling":
                case "PopCS_CA_Rolling_Instant":
                    #region Old
                    //_GridView.Columns.Add(_Col_wCompName);
                    //_GridView.Columns.Add(_Col_wCurDateTime);
                    //_GridView.Columns.Add(_Col_wAgentCode);
                    //_GridView.Columns.Add(_Col_wAgentCName);
                    //_GridView.Columns.Add(_Col_wChipCode);
                    //_GridView.Columns.Add(_Col_wCurrCode);
                    //_GridView.Columns.Add(_Col_wCashRollS);
                    //_GridView.Columns.Add(_Col_wCashRollC);
                    //_GridView.Columns.Add(_Col_wIOURoll);
                    //_GridView.Columns.Add(_Col_wCIOURoll);
                    //_GridView.Columns.Add(_Col_wTotRollAmt);
                    //if (UcCompAllStatusVM.wCompNo != 0) {
                    //    _GridView.Columns.Add(_Col_wCageDailyBal);
                    //    _GridView.Columns.Add(_Col_wCageMthBal);
                    //}
                    //else {
                    //    _GridView.Columns.Add(_Col_wDailyBal);
                    //    _GridView.Columns.Add(_Col_wMthBal);
                    //}
                    //_GridView.Columns.Add(_Col_wUpdByCName);
                    #endregion Old

                    //_GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCageCName);
                    //_GridView.Columns.Add(_Col_wChipCode);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wRollAmt);
                    break;

                case "PopPaymentMethod":
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wIOUNonOutstandingExpire);
                    _GridView.Columns.Add(_Col_wIOUOutstandingExpire);
                    _GridView.Columns.Add(_Col_wOperationNonOutstandingExpire);
                    _GridView.Columns.Add(_Col_wOperationOutstandingExpire);
                    _GridView.Columns.Add(_Col_wForeignNonOutstandingExpire);
                    _GridView.Columns.Add(_Col_wForeignOutstandingExpire);
                    _GridView.Columns.Add(_Col_wDayPassed);
                    _GridView.Columns.Add(_Col_wResponse);
                    _GridView.Columns.Add(_Col_wLastContactDate);

                    break;

                case "PopPaymentMethodDtl":
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wIOUNonOutstandingExpire);
                    _GridView.Columns.Add(_Col_wIOUOutstandingExpire);
                    _GridView.Columns.Add(_Col_wOperationNonOutstandingExpire);
                    _GridView.Columns.Add(_Col_wOperationOutstandingExpire);
                    _GridView.Columns.Add(_Col_wForeignNonOutstandingExpire);
                    _GridView.Columns.Add(_Col_wForeignOutstandingExpire);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wLastContactDate);

                    break;

                case "PopBFDrink":
                    _GridView.Columns.Add(_Col_wYearMth);
                    //_GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_txtAmount);
                    _GridView.Columns.Add(_Col_wSettleAmt_CurMthEnd_Inst);
                    _GridView.Columns.Add(_Col_txtOutstandAmt);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wExpirePeriod);
                    _GridView.Columns.Add(_Col_wRemark_Instant);
                    break;
                case "PopEXPDrink":

                    //_GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wDate);
                    _GridView.Columns.Add(_Col_wCurDateTime);
                    _GridView.Columns.Add(_Col_wCustName);
                    _GridView.Columns.Add(_Col_wVoucherNo);
                    _GridView.Columns.Add(_Col_wRoomNo);
                    _GridView.Columns.Add(_Col_wExpTypeCode);
                    _GridView.Columns.Add(_Col_wExpDesc);
                    _GridView.Columns.Add(_Col_wUnit);
                    _GridView.Columns.Add(_Col_wCurCode);
                    _GridView.Columns.Add(_Col_wPrice);
                    _GridView.Columns.Add(_Col_wAmount_Total);
                    _GridView.Columns.Add(_Col_wAmountHKD_Total);//2018-02-24 R#44410,OP#14782 [BTM API]AgentCard加消費貨幣和金額參數 (Branch:TeamB-MemberShip)

                    _GridView.Columns.Add(_Col_wRoomExpAmt);
                    _GridView.Columns.Add(_Col_wRoomBookDt);
                    _GridView.Columns.Add(_Col_wRoomCheckInDt);
                    _GridView.Columns.Add(_Col_wRoomDeptDt);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wRoomCfmCode);
                    _GridView.Columns.Add(_Col_wVoucherDt);
                    _GridView.Columns.Add(_Col_wExpGroup);

                    break;

                case "PopCurrMTHDrink":
                    _GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wAgentCode_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wDnAgentCode_wAgentCode);
                    _GridView.Columns.Add(_Col_wDnAgentCName);
                    _GridView.Columns.Add(_Col_wRollTypeCodeCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wRollingOrg);
                    _GridView.Columns.Add(_Col_wDrinkRate);
                    _GridView.Columns.Add(_Col_wDrinkShareOrg);
                    _GridView.Columns.Add(_Col_wDrinkNonShareOrg);
                    _GridView.Columns.Add(_Col_wDrinkGrpStr);

                    break;

                case "PopupGetAgentComm":
                case "PopupGetAgentSharePoint":
                case "PopupGetAgentNonSharePoint":
                    _GridView.Columns.Add(_Col_wCageCName);
                    //_GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wAgentCode_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wDnAgentCode_wAgentCode);
                    _GridView.Columns.Add(_Col_wDnAgentCName);
                    _GridView.Columns.Add(_Col_wGameType);
                    _GridView.Columns.Add(_Col_wRollTypeCodeCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wRollingOrg);
                    _GridView.Columns.Add(_Col_wCommRate);
                    _GridView.Columns.Add(_Col_wDrinkRate);
                    _GridView.Columns.Add(_Col_wCommOrg);
                    _GridView.Columns.Add(_Col_wDrinkShareOrg);
                    _GridView.Columns.Add(_Col_wDrinkNonShareOrg);
                    _GridView.Columns.Add(_Col_wDrinkGrpStr);
                    _GridView.Columns.Add(_Col_wIsLocalCapitalStr);

                    break;

                case "PopupDLAgentExpCredit":
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wExpCreditAmt);
                    _GridView.Columns.Add(_Col_wExpUnlimtedCredit);
                    break;

                case "Dev_PopCS_CI_wTTLIOUPenalty":
                case "Dev_PopCS_CI_wTTLIOUPenalty_F":
                case "Dev_PopCS_CI_wTTLIOUPenalty_Y":
                case "Dev_PopCS_CI_wIOUPenalty":
                case "Dev_PopCS_CI_wIOUPenalty_F":
                case "Dev_PopCS_CI_wIOUPenalty_Y":
                    _GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wYearMth);
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);

                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wPenaltyStartDate);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wToCurrCode);

                    _GridView.Columns.Add(_Col_wBFRemain);
                    _GridView.Columns.Add(_Col_wBFRemain_RatedTo);

                    _GridView.Columns.Add(_Col_wRtnAmt);
                    _GridView.Columns.Add(_Col_wRtnAmt_RatedTo);

                    _GridView.Columns.Add(_Col_wRtnDate);
                    _GridView.Columns.Add(_Col_wPenaltyDays);
                    _GridView.Columns.Add(_Col_wPenaltyRate);

                    _GridView.Columns.Add(_Col_wInAmt);
                    _GridView.Columns.Add(_Col_wInAmt_RatedTo);

                    _GridView.Columns.Add(_Col_txtwRemainPenalty);
                    _GridView.Columns.Add(_Col_txtwRemainPenalty_RatedTo);

                    _GridView.Columns.Add(_Col_wIOUPenalty);
                    _GridView.Columns.Add(_Col_wIOUPenalty_RatedTo);

                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wUpdCName);
                    break;
                case "Dev_PopCS_CI_wTTLIOUPenalty_CH"://OP#38950 個人借貸Popup
                case "Dev_PopCS_CI_wIOUPenalty_CH":
                    _GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wBorrowerDate_CH);
                    _GridView.Columns.Add(_Col_wPenaltyStartDate);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wToCurrCode);
                    _GridView.Columns.Add(_Col_wBFRemain);
                    _GridView.Columns.Add(_Col_wBFRemain_RatedTo);
                    _GridView.Columns.Add(_Col_wPenaltyRate);
                    //UI上有重複個人借貸到期日
                    _GridView.Columns.Add(_Col_wPenaltyDays);
                    _GridView.Columns.Add(_Col_wInAmt);
                    _GridView.Columns.Add(_Col_wInAmt_RatedTo);
                    _GridView.Columns.Add(_Col_txtwRemainPenalty);
                    _GridView.Columns.Add(_Col_wIOUPenalty_CH_ExpiryDate);
                    _GridView.Columns.Add(_Col_wUpdCName);
                    break;
                case "PopWinLossEditLog":
                    _GridView.Columns.Add(_Col_AgentCode_Display);
                    _GridView.Columns.Add(_Col_wCName);
                    _GridView.Columns.Add(_Col_wAccountType);
                    _GridView.Columns.Add(_Col_wDealCName);
                    _GridView.Columns.Add(_Col_wPlayRatio);
                    _GridView.Columns.Add(_Col_wCustName);
                    _GridView.Columns.Add(_Col_wCapitalRemark);
                    _GridView.Columns.Add(_Col_wLeaveRemark);
                    _GridView.Columns.Add(_Col_wCustRemark);
                    _GridView.Columns.Add(_Col_wLikeRemark);
                    _GridView.Columns.Add(_Col_wRealStartTime);
                    _GridView.Columns.Add(_Col_wRealEndTime);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wWinLossAmt);
                    _GridView.Columns.Add(_Col_wRollingAmt);
                    _GridView.Columns.Add(_Col_wPlayType);
                    _GridView.Columns.Add(_Col_wRefNoBPlay);
                    _GridView.Columns.Add(_Col_wTopAmt);
                    _GridView.Columns.Add(_Col_wUpdByCName);
                    _GridView.Columns.Add(_Col_wUpdDt);
                    break;
                case "PopTripPointView":
                    /* 2021-01-13 OP#42165, [新會籍] 行程積分 */
                    _GridView.Columns.Add(_Col_wYearMth);
                    _GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_txtAmount);

                    _GridView.Columns.Add(_Col_wSettleAmt_CurMthEnd_Inst);
                    _GridView.Columns.Add(_Col_txtOutstandAmt);
                    _GridView.Columns.Add(_Col_wExpirePeriod);
                    _GridView.Columns.Add(_Col_wRemark_Instant);
                    /*  2021-01-13 OP#42165, [新會籍] 行程積分   END  */

                    break;
            }

            #endregion Function

            #region Call Popup

            switch (_pPage) {
                case "AgentSummary":
                    CreatePopup_AgentSummary(_pValue);
                    break;
                //上線　借單詳情
                case "PopCredit_Summary_UpLv":

                    #region PopCredit_Summary_UpLv

                    int _AgentLvl = (int)PopCredit_Summary_UpLv.Where(q => q.wAgentCodeIn == _pValue).FirstOrDefault().wAgentLevel;
                    List<GetAgentSummaryCredit_UpLvlResult> PopCredit_Summary_UpLv_Summary = PopCredit_Summary_UpLv.Where(q => q.wAgentCodeIn == _pValue || q.wAgentLevel > _AgentLvl).ToList();

                    List<GetAgentSummaryCredit_UpLvl_AgentLevelResult> _tmpAgentLevel = PopCredit_Summary_UpLv_AgLv.Where(q => q.wLvlAgentCodeIn == _pValue).ToList();
                    List<GetAgentSummaryCredit_UpLvl_DtlResult> _PopCredit_Summary_UpLv_Data = new List<GetAgentSummaryCredit_UpLvl_DtlResult>(PopCredit_Summary_UpLv_Dtl.Where(q => _tmpAgentLevel.Select(p => p.wAgentCodeIn).Contains(q.wAgentCodeIn)).OrderBy(o => o.wAgentCode).ThenByDescending(o => o.wCheckOutDateTime));

                    Cal_CreditSummary(_pValue, PopCredit_Summary_UpLv_Summary.ToList(), _PopCredit_Summary_UpLv_Data.ToList(), false);
                    Cal_CreditSummary(_pValue, PopCredit_Summary_UpLv_Summary.ToList(), PopCredit_Summary_UpLv_AgLv.ToList(), _PopCredit_Summary_UpLv_Data.ToList());

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(_PopCredit_Summary_UpLv_Data),
                        pDataSet_Summary = new List<PopupList_Summary>() {
                            new PopupList_Summary() { Title = Lang.wIOUAmount_10k, Value = Convert_10K(_PopCredit_Summary_UpLv_Data.Where(q => q.wIsNormalM == "Y" && q.wIsFreeze == "N" && q.wIOUType == "IOU").Sum(q => q.wRealOutStanding)) },
                            new PopupList_Summary() { Title = Lang.txtFreezeAmt10K, Value = Convert_10K(_PopCredit_Summary_UpLv_Data.Where(q => q.wIsFreeze == "Y").Sum(q => q.wOutstanding)) },

                            new PopupList_Summary() { Title = Lang.txtDebuctMthInt + "(" + Lang.global_txt10k + ")",
                                Value = Convert_10K(PopCredit_Summary_UpLv_Summary.Where(q => q.wAgentCodeIn != _pValue).Sum(q => q.wMthInterestAmt) -
                                PopCredit_Summary_UpLv_Summary.Where(q => q.wAgentCodeIn != _pValue).Sum(q => q.wRealMonthlyInterest)) },

                            new PopupList_Summary() { Title = Lang.txtDebuctDLCapital + "(" + Lang.global_txt10k + ")",
                                Value = Convert_10K(PopCredit_Summary_UpLv_Summary.Where(q => q.wAgentCodeIn != _pValue).Sum(q => q.wCapitalAmt) -
                                PopCredit_Summary_UpLv_Summary.Where(q => q.wAgentCodeIn != _pValue).Sum(q => q.wRealDLCapital)) },
                        },
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCredit_Summary_UpLv

                    break;

                case "PopCS_TtlOutstanding":

                    #region PopCS_TtlOutstanding

                    List<GetAgentSummaryCredit_UpLvl_DtlResult> _PopCS_TtlOutstanding_Data = new List<GetAgentSummaryCredit_UpLvl_DtlResult>(new List<GetAgentSummaryCredit_UpLvl_DtlResult>(AgentSummaryCredit_UpLvl_Dtl_Filter.Where(q => PopCredit_Summary_AgLv.Select(p => p.wAgentCodeIn).Contains(q.wAgentCodeIn) && (q.wTranType != "TSO" && q.wTranType != "CWO")).OrderBy(o => o.wAgentCode).ThenByDescending(o => o.wCheckOutDateTime)));

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(_PopCS_TtlOutstanding_Data),
                        pDataSet_Summary = new List<PopupList_Summary>() {
                            new PopupList_Summary() { Title = Lang.wIOUAmount_10k, Value = Convert_10K(_PopCS_TtlOutstanding_Data.Where(q => q.wIsNormalM == "Y" && q.wIsFreeze == "N" && q.wIOUType == "IOU").Sum(q => q.wRealOutStanding)) },
                            //new PopupList_Summary() { Title = Lang.wCashRollC_10k, Value = Convert_10K(_PopCS_TtlOutstanding_Data.Where(q => q.wIsNormalM == "Y" && q.wIsFreeze == "N" && q.wIOUType == "CH").Sum(q => q.wRealOutStanding)) },
                            new PopupList_Summary() { Title = Lang.global_txtOperate + "(" + Lang.global_txt10k + ")", Value = Convert_10K(_PopCS_TtlOutstanding_Data.Where(q => q.wIsNormalM == "N" && q.wType == "Y").Sum(q => q.wRealOutStanding)) },
                            new PopupList_Summary() { Title = Lang.global_txtForeign + "(" + Lang.global_txt10k + ")", Value = Convert_10K(_PopCS_TtlOutstanding_Data.Where(q => q.wIsNormalM == "N" && q.wType == "F").Sum(q => q.wRealOutStanding)) },
                            new PopupList_Summary() { Title = Lang.txtFreezeAmt10K, Value = Convert_10K(_PopCS_TtlOutstanding_Data.Where(q => q.wIsFreeze == "Y").Sum(q => q.wOutstanding)) },

                            new PopupList_Summary() { Title = Lang.txtDebuctMthInt + "(" + Lang.global_txt10k + ")",
                                Value = Convert_10K(PopCredit_Summary.Where(q => q.wAgentCodeIn != __AgentCodeIn).Sum(q => q.wMthInterestAmt) -
                                PopCredit_Summary.Where(q => q.wAgentCodeIn != __AgentCodeIn).Sum(q => q.wRealMonthlyInterest)) },

                            new PopupList_Summary() { Title = Lang.txtDebuctDLCapital + "(" + Lang.global_txt10k + ")",
                                Value = Convert_10K(PopCredit_Summary.Where(q => q.wAgentCodeIn != __AgentCodeIn).Sum(q => q.wCapitalAmt) -
                                PopCredit_Summary.Where(q => q.wAgentCodeIn != __AgentCodeIn).Sum(q => q.wRealDLCapital)) },
                        },
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_TtlOutstanding

                    break;

                case "PopCS_TtlExpireOutstanding":

                    #region PopCS_TtlExpireOutstanding

                    List<GetAgentSummaryCredit_UpLvl_DtlResult> _PopCS_TtlExpireOutstanding_Data = new List<GetAgentSummaryCredit_UpLvl_DtlResult>(new List<GetAgentSummaryCredit_UpLvl_DtlResult>(AgentSummaryCredit_UpLvl_Dtl_Filter.Where(q => PopCredit_Summary_AgLv.Select(p => p.wAgentCodeIn).Contains(q.wAgentCodeIn) && (q.wTranType != "TSO" && q.wTranType != "CWO" && (q.wExpriedDay < 0) || q.wIsFreeze == "Y")).OrderBy(o => o.wAgentCode).ThenByDescending(o => o.wCheckOutDateTime)));

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(AgentSummaryCredit_UpLvl_Dtl_Filter.Where(q => PopCredit_Summary_AgLv.Select(p => p.wAgentCodeIn).Contains(q.wAgentCodeIn) && (q.wTranType != "TSO" && q.wTranType != "CWO" && (q.wExpriedDay < 0) || q.wIsFreeze == "Y")).OrderBy(o => o.wAgentCode).ThenByDescending(o => o.wCheckOutDateTime)),
                        pDataSet_Summary = new List<PopupList_Summary>() {
                            new PopupList_Summary() { Title = Lang.wIOUAmount_10k, Value = Convert_10K(_PopCS_TtlExpireOutstanding_Data.Where(q => q.wIsNormalM == "Y" && q.wIsFreeze == "N" && q.wIOUType == "IOU" && q.wIsCheckOut == "Y").Sum(q => q.wRealOutStanding)) },
                            //new PopupList_Summary() { Title = Lang.wCashRollC_10k, Value = Convert_10K(_PopCS_TtlExpireOutstanding_Data.Where(q => q.wIsNormalM == "Y" && q.wIsFreeze == "N" && q.wIOUType == "CH" && q.wIsCheckOut == "Y").Sum(q => q.wRealOutStanding)) },
                            new PopupList_Summary() { Title = Lang.global_txtOperate + "(" + Lang.global_txt10k + ")", Value = Convert_10K(_PopCS_TtlExpireOutstanding_Data.Where(q => q.wIsNormalM == "N" && q.wType == "Y" && q.wIsCheckOut == "Y").Sum(q => q.wRealOutStanding)) },
                            new PopupList_Summary() { Title = Lang.global_txtForeign + "(" + Lang.global_txt10k + ")", Value = Convert_10K(_PopCS_TtlExpireOutstanding_Data.Where(q => q.wIsNormalM == "N" && q.wType == "F" && q.wIsCheckOut == "Y").Sum(q => q.wRealOutStanding)) },
                            new PopupList_Summary() { Title = Lang.txtFreezeAmt10K, Value = Convert_10K(_PopCS_TtlExpireOutstanding_Data.Where(q => q.wIsFreeze == "Y").Sum(q => q.wOutstanding)) },

                            new PopupList_Summary() { Title = Lang.txtDebuctMthInt + "(" + Lang.global_txt10k + ")",
                                Value = Convert_10K(PopCredit_Summary.Sum(q => q.wRealDeductionMonthlyInterest)) },

                            new PopupList_Summary() { Title = Lang.txtDebuctDLCapital + "(" + Lang.global_txt10k + ")",
                                Value = Convert_10K(PopCredit_Summary.Sum(q => q.wRealExpireDLCapital)) },
                        },
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_TtlExpireOutstanding

                    break;

                case "PopCS_TtlSettleStatusOutstanding":

                    #region PopCS_TtlSettleStatusOutstanding

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(AgentSummaryCredit_UpLvl_Dtl_Filter.Where(q => PopCredit_Summary_AgLv.Select(p => p.wAgentCodeIn).Contains(q.wAgentCodeIn) && (q.wTranType != "TSO" && q.wTranType != "CWO") && q.wIsCheckOut == "N" && q.wIsNormalM == "N").OrderBy(o => o.wAgentCode).ThenByDescending(o => o.wCheckOutDateTime)),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_TtlSettleStatusOutstanding

                    break;

                case "PopCS_TtlIOUStore":

                    #region PopCS_TtlIOUStore

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(AgentSummaryCredit_UpLvl_Dtl_Filter.Where(q => PopCredit_Summary_AgLv.Select(p => p.wAgentCodeIn).Contains(q.wAgentCodeIn) && (q.wTranType == "TSO" || q.wTranType == "CWO") && q.wIsNormalM == "N" && q.wIsFreeze == "N").OrderBy(o => o.wAgentCode).ThenByDescending(o => o.wCheckOutDateTime)),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_TtlIOUStore

                    break;

                case "PopCS_CI_SO_Amount":

                    #region PopCS_CI_SO_Amount

                    GetAgentCapitalRp _PopCS_CI_SO_AmountData = __repository.GetAgentCapital(new GetAgentCapitalRt() { pAgentCodeIn = _pValue, pCurrCode = SelectedCurrency });
                    if (_PopCS_CI_SO_AmountData.wRecordCount > 0) {
                        CreatePopup_List(new PopupListModel() {
                            pView = _GridView,
                            pDataSet = new List<object>(_PopCS_CI_SO_AmountData.wLst.OrderBy(o => o.wCurrCode)),
                            pTitle = Lang.txtDetailInfo
                        });
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                    #endregion PopCS_CI_SO_Amount

                    break;
                case "PopCS_CI_M_Amount":

                    #region PopCS_CI_M_Amount

                    #region Old
                    //GetCapitalTranDtlRp _PopCS_CI_M_AmountData = __repository.GetCapitalTranDtl(new GetCapitalTranDtlRt() { pAgentCodeIn = _pValue, pStatus = 'O', pType = 'M' });
                    //if (_PopCS_CI_M_AmountData.wRecordCount > 0) {
                    //    CreatePopup_List(new PopupListModel() {
                    //        pView = _GridView,
                    //        pDataSet = new List<object>(_PopCS_CI_M_AmountData.wLst.OrderBy(o => o.wAgentCode).ThenByDescending(o => o.wCurDateTime)),
                    //        pTitle = Lang.txtDetailInfo
                    //    });
                    //}
                    //else {
                    //    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    //}
                    #endregion Old

                    GetAgentSummary_MthInterestByCompRp _PopMthInterestByCompRp =
                        __repository.GetAgentSummary_MthInterestByComp(new GetAgentSummary_MthInterestByCompRt() {
                            pAgentCodeIn = _pValue,
                            pCurrCode = SelectedCurrency
                        });

                    if (_PopMthInterestByCompRp.msg == "OK") {
                        if (_PopMthInterestByCompRp.wRecordCount > 0) {
                            CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "",
                            new PopupAgentSummaryListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_PopMthInterestByCompRp.wLst),
                                pTitle = Lang.txtDetailInfo,
                                pAgentCodeIn = _pValue,
                                pYear = UcTopDateVM.wYear,
                                pMonth = UcTopDateVM.wMonth,
                                pCompNo = 0,
                                pCageCodeIn = "",
                                pCurrCode = "",
                                pToCurrCode = SelectedCurrency,
                                pLocation = "",
                                pPage = _pPage
                            },
                            true, ActionType.INSERT);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopMthInterestByCompRp.msg);
                    }

                    #endregion PopCS_CI_M_Amount

                    break;

                case "PopCS_CI_CREDITAMT_Amount":
                case "PopCS_CI_CREDITAMT_CapitalAmt":
                case "PopCS_CI_POKER_Amt":
                case "PopCS_CI_POKERPROS_Amt":
                case "PopCS_CI_CashLoan_Amt":
                case "Dev_PopCS_CI_Credit_Amount_Foreign":
                case "Dev_PopCS_CI_Credit_Amount_Yellow":

                    string _type = "";
                    if (_pPage == "PopCS_CI_CREDITAMT_Amount")
                        _type = GetAgentCredit_AgentSummary_type_Credit; //信賃額
                    if (_pPage == "PopCS_CI_CREDITAMT_CapitalAmt")
                        _type = GetAgentCredit_AgentSummary_type_CREDITCAPITAL; //U可簽額
                    if (_pPage == "PopCS_CI_POKER_Amt")
                        _type = GetAgentCredit_AgentSummary_type_POKER; //POKER額
                    if (_pPage == "PopCS_CI_POKERPROS_Amt")
                        _type = GetAgentCredit_AgentSummary_type_POKERPROS; //POKER柴額
                    if (_pPage == "PopCS_CI_CashLoan_Amt")
                        _type = GetAgentCredit_AgentSummary_type_CashLoan; //個人借貸
                    if (_pPage == "Dev_PopCS_CI_Credit_Amount_Foreign")
                        _type = GetAgentCredit_AgentSummary_type_CREDITAMTFOREIGN; //海外
                    if (_pPage == "Dev_PopCS_CI_Credit_Amount_Yellow")
                        _type = GetAgentCredit_AgentSummary_type_CREDITAMTYELLOW; //營運

                    GetAgentCredit_AgentSummaryRp _PopCS_CI_CREDITAMT_AmountData = __repository.GetAgentCredit_AgentSummary(new GetAgentCapitalRt() { pAgentCodeIn = _pValue, pCurrCode = SelectedCurrency, pType = _type });
                    if (_PopCS_CI_CREDITAMT_AmountData.wRecordCount > 0) {
                        CreatePopup_List(new PopupListModel() {
                            pView = _GridView,
                            pDataSet = new List<object>(_PopCS_CI_CREDITAMT_AmountData.wLst.OrderBy(o => o.wCurrCode)),
                            pTitle = Lang.txtDetailInfo
                        });
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                    break;




                case "PopCS_CI_FREEZE_Amount":

                    #region PopCS_CI_FREEZE_Amount

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    where a1.wIsFreeze == "Y"
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FREEZE_Amount

                    break;

                case "PopCS_CI_FREEZE_Amount_p":

                    #region PopCS_CI_FREEZE_Amount_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsFreeze == "Y" && a1.wAgentCodeIn == AgentCodeIn
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FREEZE_Amount_p

                    break;

                case "PopCS_CI_EXPCREDITAMT_Amount_p":

                    #region PopCS_CI_EXPCREDITAMT_Amount_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(PopMonthlyInterest.OrderBy(o => o.wAgentCode_Display).ThenByDescending(o => o.wCurDateTime)),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_EXPCREDITAMT_Amount_p

                    break;

                case "PopCS_CI_SO_IOUNotExpired":

                    #region PopCS_CI_SO_IOUNotExpired

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay >= 0 && a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "IOU" && a1.wTranType == "SO"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_SO_IOUNotExpired

                    break;

                case "PopCS_CI_SO_IOUNotExpired_p":

                    #region PopCS_CI_SO_IOUNotExpired_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay >= 0 && a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "IOU" && a1.wTranType == "SO" && a1.wAgentCodeIn == AgentCodeIn
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_SO_IOUNotExpired_p

                    break;

                case "PopCS_CI_SO_IOUExpired":

                    #region PopCS_CI_SO_IOUExpired

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay < 0 && a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "IOU" && a1.wTranType == "SO"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_SO_IOUExpired

                    break;

                case "PopCS_CI_SO_IOUExpired_p":

                    #region PopCS_CI_SO_IOUExpired_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay < 0 && a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "IOU" && a1.wTranType == "SO" && a1.wAgentCodeIn == AgentCodeIn
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_SO_IOUExpired_p

                    break;

                case "PopCS_CI_SO_IOU":

                    #region PopCS_CI_SO_IOU

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "IOU" && a1.wTranType == "SO"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_SO_IOU

                    break;

                case "PopCS_CI_SO_IOU_p":

                    #region PopCS_CI_SO_IOU_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "IOU" && a1.wTranType == "SO" && a1.wAgentCodeIn == AgentCodeIn
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_SO_IOU_p

                    break;

                case "PopCS_CI_CREDITAMTU_IOUNotExpired":

                    #region PopCS_CI_CREDITAMTU_IOUNotExpired

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay >= 0 && a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "IOU" && a1.wTranType != "SO"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_CREDITAMTU_IOUNotExpired

                    break;

                case "PopCS_CI_CREDITAMTU_IOUNotExpired_p":

                    #region PopCS_CI_CREDITAMTU_IOUNotExpired_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay >= 0 && a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "IOU" && a1.wTranType != "SO" && a1.wAgentCodeIn == AgentCodeIn
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_CREDITAMTU_IOUNotExpired_p

                    break;

                case "PopCS_CI_CREDITAMTU_IOUExpired":

                    #region PopCS_CI_CREDITAMTU_IOUExpired

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay < 0 && a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "IOU" && a1.wTranType != "SO"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_CREDITAMTU_IOUExpired

                    break;

                case "PopCS_CI_CREDITAMTU_IOUExpired_p":

                    #region PopCS_CI_CREDITAMTU_IOUExpired_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay < 0 && a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "IOU" && a1.wTranType != "SO" && a1.wAgentCodeIn == AgentCodeIn
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_CREDITAMTU_IOUExpired_p

                    break;

                case "PopCS_CI_CREDITAMTU_IOU":

                    #region PopCS_CI_CREDITAMTU_IOU

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "IOU" && a1.wTranType != "SO"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_CREDITAMTU_IOU

                    break;

                case "PopCS_CI_CREDITAMTU_IOU_p":

                    #region PopCS_CI_CREDITAMTU_IOU_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "IOU" && a1.wTranType != "SO" && a1.wAgentCodeIn == AgentCodeIn
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_CREDITAMTU_IOU_p

                    break;

                case "PopCS_CI_CASHTYPECH_IOUNotExpired":

                    #region PopCS_CI_CASHTYPECH_IOUNotExpired

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay >= 0 && a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "CH" && a1.wAgentCodeIn == AgentCodeIn
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_CASHTYPECH_IOUNotExpired

                    break;

                case "PopCS_CI_CASHTYPECH_IOUExpired":

                    #region PopCS_CI_CASHTYPECH_IOUExpired

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay < 0 && a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "CH" && a1.wAgentCodeIn == AgentCodeIn
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_CASHTYPECH_IOUExpired

                    break;

                case "PopCS_CI_CASHTYPECH_IOU":

                    #region PopCS_CI_CASHTYPECH_IOU

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "Y" && a1.wIsFreeze == "N" && a1.wIOUType == "CH" && a1.wAgentCodeIn == AgentCodeIn
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_CASHTYPECH_IOU

                    break;

                case "PopCS_CI_FOREIGN_IOUNotExpired":

                    #region PopCS_CI_FOREIGN_IOUNotExpired

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay >= 0 && a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "FIOU"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FOREIGN_IOUNotExpired

                    break;

                case "PopCS_CI_FOREIGN_IOUNotExpired_p":

                    #region PopCS_CI_FOREIGN_IOUNotExpired_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay >= 0 && a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "FIOU" && a1.wAgentCodeIn == AgentCodeIn
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FOREIGN_IOUNotExpired_p

                    break;

                case "PopCS_CI_FOREIGN_IOUExpired":

                    #region PopCS_CI_FOREIGN_IOUExpired

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay < 0 && a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "FIOU"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FOREIGN_IOUExpired

                    break;


                case "PopCS_CI_FOREIGN_IOUExpired_p":

                    #region PopCS_CI_FOREIGN_IOUExpired_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay < 0 && a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "FIOU" && a1.wAgentCodeIn == AgentCodeIn
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FOREIGN_IOUExpired_p

                    break;
                case "PopCS_CI_FOREIGN_IOUExpired_Loan":

                    #region PopCS_CI_FOREIGN_IOUExpired_Loan

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay < 0 && a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "FIOU" &&
                                                                                (a1.wTranType != "CWO" && a1.wTranType != "TSO") && a1.wIsCheckOut == "Y"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FOREIGN_IOUExpired_Loan

                    break;
                case "PopCS_CI_FOREIGN_IOUExpired_Loan_p":

                    #region PopCS_CI_FOREIGN_IOUExpired_Loan_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay < 0 && a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "FIOU" && a1.wAgentCodeIn == AgentCodeIn &&
                                                                                (a1.wTranType != "CWO" && a1.wTranType != "TSO") && a1.wIsCheckOut == "Y"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FOREIGN_IOUExpired_Loan_p

                    break;

                case "PopCS_CI_FOREIGN_IOU":

                    #region PopCS_CI_FOREIGN_IOU

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "FIOU"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FOREIGN_IOU

                    break;

                case "PopCS_CI_FOREIGN_IOU_p":

                    #region PopCS_CI_FOREIGN_IOU_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "FIOU" && a1.wAgentCodeIn == AgentCodeIn
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FOREIGN_IOU_p

                    break;

                case "PopCS_CI_FOREIGN_IOU_Loan":

                    #region PopCS_CI_FOREIGN_IOU_Loan

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "FIOU" &&
                                                          (a1.wTranType != "CWO" && a1.wTranType != "TSO") && a1.wIsCheckOut == "Y"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FOREIGN_IOU_Loan

                    break;

                case "PopCS_CI_FOREIGN_IOU_Loan_p":

                    #region PopCS_CI_FOREIGN_IOU_Loan_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "FIOU" && a1.wAgentCodeIn == AgentCodeIn &&
                                                         (a1.wTranType != "CWO" && a1.wTranType != "TSO") && a1.wIsCheckOut == "Y"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FOREIGN_IOU_Loan_p

                    break;

                case "PopCS_CI_FOREIGN_IOU_Store":

                    #region PopCS_CI_FOREIGN_IOU_Store

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "FIOU" &&
                                                           (a1.wTranType == "CWO" || a1.wTranType == "TSO") && a1.wIsCheckOut == "Y"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FOREIGN_IOU_Store

                    break;
                case "PopCS_CI_FOREIGN_IOU_Store_p":

                    #region PopCS_CI_FOREIGN_IOU_Store_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "FIOU" && a1.wAgentCodeIn == AgentCodeIn &&
                                                           (a1.wTranType == "CWO" || a1.wTranType == "TSO") && a1.wIsCheckOut == "Y"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FOREIGN_IOU_Store_p

                    break;
                case "PopCS_CI_FOREIGN_IOU_NSettle":

                    #region PopCS_CI_FOREIGN_IOU_NSettle

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "FIOU" &&
                                                          (a1.wTranType != "CWO" && a1.wTranType != "TSO") && a1.wIsCheckOut == "N"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FOREIGN_IOU_NSettle
                    break;

                case "PopCS_CI_FOREIGN_IOU_NSettle_p":

                    #region PopCS_CI_FOREIGN_IOU_NSettle_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "FIOU" && a1.wAgentCodeIn == AgentCodeIn &&
                                                            (a1.wTranType != "CWO" && a1.wTranType != "TSO") && a1.wIsCheckOut == "N"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FOREIGN_IOU_NSettle_p
                    break;

                case "PopCS_CI_OPERATE_IOUNotExpired":

                    #region PopCS_CI_OPERATE_IOUNotExpired

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay >= 0 && a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "YIOU"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_OPERATE_IOUNotExpired

                    break;

                case "PopCS_CI_OPERATE_IOUNotExpired_p":

                    #region PopCS_CI_OPERATE_IOUNotExpired_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay >= 0 && a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "YIOU" && a1.wAgentCodeIn == AgentCodeIn
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_OPERATE_IOUNotExpired_p

                    break;

                case "PopCS_CI_OPERATE_IOUExpired":

                    #region PopCS_CI_OPERATE_IOUExpired

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay < 0 && a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "YIOU"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_OPERATE_IOUExpired

                    break;

                case "PopCS_CI_OPERATE_IOUExpired_p":

                    #region PopCS_CI_OPERATE_IOUExpired_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay < 0 && a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "YIOU" && a1.wAgentCodeIn == AgentCodeIn
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_OPERATE_IOUExpired_p

                    break;

                case "PopCS_CI_OPERATE_IOUExpired_Loan":

                    #region PopCS_CI_OPERATE_IOUExpired_Loan

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay < 0 && a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "YIOU" &&
                                                                         (a1.wTranType != "CWO" && a1.wTranType != "TSO") && a1.wIsCheckOut == "Y"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_OPERATE_IOUExpired_Loan

                    break;

                case "PopCS_CI_OPERATE_IOUExpired_Loan_p":

                    #region PopCS_CI_OPERATE_IOUExpired_Loan_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wExpriedDay < 0 && a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "YIOU" && a1.wAgentCodeIn == AgentCodeIn &&
                                                                        (a1.wTranType != "CWO" && a1.wTranType != "TSO") && a1.wIsCheckOut == "Y"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_OPERATE_IOUExpired_Loan_p

                    break;

                case "PopCS_CI_OPERATE_IOU":

                    #region PopCS_CI_OPERATE_IOU

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "YIOU"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_OPERATE_IOU

                    break;

                case "PopCS_CI_OPERATE_IOU_p":

                    #region PopCS_CI_OPERATE_IOU_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "YIOU" && a1.wAgentCodeIn == AgentCodeIn
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_OPERATE_IOU_p

                    break;
                case "PopCS_CI_OPERATE_IOU_Loan":

                    #region PopCS_CI_OPERATE_IOU_Loan

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "YIOU" &&
                                                          (a1.wTranType != "CWO" && a1.wTranType != "TSO") && a1.wIsCheckOut == "Y"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_OPERATE_IOU_Loan

                    break;

                case "PopCS_CI_OPERATE_IOU_Loan_p":

                    #region PopCS_CI_OPERATE_IOU_Loan_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "YIOU" && a1.wAgentCodeIn == AgentCodeIn &&
                                                         (a1.wTranType != "CWO" && a1.wTranType != "TSO") && a1.wIsCheckOut == "Y"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_OPERATE_IOU_Loan_p

                    break;

                case "PopCS_CI_OPERATE_IOU_Store":

                    #region PopCS_CI_OPERATE_IOU_Store

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "YIOU" &&
                                                           (a1.wTranType == "CWO" || a1.wTranType == "TSO") && a1.wIsCheckOut == "Y"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_OPERATE_IOU_Store

                    break;
                case "PopCS_CI_OPERATE_IOU_Store_p":

                    #region PopCS_CI_OPERATE_IOU_Store_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "YIOU" && a1.wAgentCodeIn == AgentCodeIn &&
                                                           (a1.wTranType == "CWO" || a1.wTranType == "TSO") && a1.wIsCheckOut == "Y"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_OPERATE_IOU_Store_p

                    break;
                case "PopCS_CI_OPERATE_IOU_NSettle":

                    #region PopCS_CI_OPERATE_IOU_NSettle

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "YIOU" &&
                                                          (a1.wTranType != "CWO" && a1.wTranType != "TSO") && a1.wIsCheckOut == "N"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_OPERATE_IOU_NSettle
                    break;

                case "PopCS_CI_OPERATE_IOU_NSettle_p":

                    #region PopCS_CI_OPERATE_IOU_NSettle_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(from a1 in PopCredit_Summary_Dtl
                                                    where a1.wIsNormalM == "N" && a1.wIsFreeze == "N" && a1.wIOUType == "YIOU" && a1.wAgentCodeIn == AgentCodeIn &&
                                                            (a1.wTranType != "CWO" && a1.wTranType != "TSO") && a1.wIsCheckOut == "N"
                                                    orderby a1.wAgentCode, a1.wCheckOutDateTime descending
                                                    select a1),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_OPERATE_IOU_NSettle_p
                    break;

                case "PopGetAgentSummary_RollingAmtDtl":

                    #region PopGetAgentSummary_RollingAmtDtl

                    _pRecord.ToString();

                    //GetAgentSummary_RollingAmtDtlRp _PopRollingAmtDtl =
                    //    __repository.GetAgentSummary_RollingAmtDtl(new GetAgentSummary_RollingAmtDtlRt() {
                    //        pAgentCodeIn = AgentCodeIn,
                    //        pYearMth = __UcDateVM.wYearMth,
                    //        pLocationGrp = __UcCompanyVM.SelectedLocation.wLocationGrp,
                    //        pCompNo = __UcCompanyVM.wCompNo,
                    //        pChipCode = ((GetAgentSummary_RollingAmtResult)_pRecord).wChipCode,
                    //        pCurrCode = ((GetAgentSummary_RollingAmtResult)_pRecord).wCurrCode,
                    //        pShowType = ((GetAgentSummary_RollingAmtResult)_pRecord).wCounterType
                    //    });
                    //if (_PopRollingAmtDtl.wLst != null) {
                    //    CreatePopup_List(new PopupListModel() {
                    //        pView = _GridView,
                    //        pDataSet = new List<object>(_PopRollingAmtDtl.wLst),
                    //        pTitle = ""
                    //    });
                    //}
                    GetRollingByYearMthRt _rt = new GetRollingByYearMthRt() {
                        pAgentCodeIn = AgentCodeIn,
                        pYearMth = __UcDateVM.wYearMth,
                        pLocationGrp = __UcCompanyVM.SelectedLocation.wLocationGrp,
                        pCompNo = __UcCompanyVM.wCompNo,
                        pChipCode = ((GetAgentSummary_RollingAmtResult)_pRecord).wChipCode,
                        pCurrCode = ((GetAgentSummary_RollingAmtResult)_pRecord).wCurrCode,
                        pShowType = ((GetAgentSummary_RollingAmtResult)_pRecord).wCounterType,
                        pShowSubLevel = wRbStanda ? "N" : "Y",
                        pIncludeProgramRolling = ProgramRolling
                    };
                    GetRollingByYearMthRp _u = __repository.GetRollingByYearMth(_rt);
                    if (_u.wLst != null) {
                        CreatePopup(typeof(Agent.Popup.View.PopupByCageItemView),
                            "",
                            new ModelBase() { bData = _u, bMsg = "RollingDtl" },
                            true,
                            ActionType.NONE);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                    #endregion PopGetAgentSummary_RollingAmtDtl

                    break;
                case "PopCustWinLossChange":
                    GetCustWinLossTranEditLogRp _GetCustWinLossTranEditLogRp = __repository.GetCustWinLossTranEditLog(new GetCustWinLossTranEditLogRt() {

                        pCustWinLossTranRID = ((GetCustWinLossTranListResult)_pRecord).RowID
                    });

                    if (_GetCustWinLossTranEditLogRp.msg == "OK") {
                        CreatePopup_List(new PopupListModel() {
                            pView = _GridView,
                            pDataSet = new List<object>(_GetCustWinLossTranEditLogRp.wLst.ToList()),
                            pTitle = Lang.txtCustWinLossChangeLog
                        });
                    }

                    break;
                /* */
                case "PopCS_CA_ChipTranB":

                    #region "PopCS_CA_ChipTran"

                    _pRecord.ToString();

                    GetAgentSummary_BAmountByCurrCodeRp _PopBAmountByCurrCodeRp =
                        __repository.GetAgentSummary_BAmountByCurrCode(new GetAgentSummary_BAmountByCurrCodeRt() {
                            pAgentCodeIn = AgentCodeIn,
                            pYear = UcTopDateVM.wYear,
                            pMonth = UcTopDateVM.wMonth,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                            pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                            pLocation = UcCompAllStatusVM.wLocation
                        });
                    if (((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode != "HKD")
                        _GridView.Columns.Add(_Col_wBAmountHKD);
                    if (_PopBAmountByCurrCodeRp.msg == "OK") {
                        if (_PopBAmountByCurrCodeRp.wRecordCount > 0) {
                            CreatePopup(typeof(View.Popup.PopupAgentSummaryListViewV2), "",
                            new PopupAgentSummaryListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_PopBAmountByCurrCodeRp.wLst),
                                pHeaderSet = new List<object>(_PopBAmountByCurrCodeRp.wLst.GroupBy(x => new {
                                    x.wLocation,
                                    x.wCurrCName
                                }).Select(a => new GetAgentSummary_BAmountByCurrCodeResult {
                                    wLocation = a.Key.wLocation,
                                    wCurrCName = a.Key.wCurrCName,
                                    wBChip_Win = a.Sum(b => b.wBChip_Win),
                                    wBChip_Store = a.Sum(b => b.wBChip_Store),
                                    wBAmountHKD = a.Sum(b => b.wBAmountHKD),
                                    wIsSelected = false,
                                    wSubList = _PopBAmountByCurrCodeRp.wLst.Where(x => (x.wLocation == a.Key.wLocation) && (x.wCurrCName == a.Key.wCurrCName)).ToList()

                                })),
                                pTitle = Lang.txtDetailInfo,
                                pAgentCodeIn = AgentCodeIn,
                                pYear = UcTopDateVM.wYear,
                                pMonth = UcTopDateVM.wMonth,
                                pCompNo = UcCompAllStatusVM.wCompNo,
                                pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                                pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                                pLocation = UcCompAllStatusVM.wLocation,
                                pPage = _pPage
                            },
                            true, ActionType.INSERT);
                            //CreatePopupAgentSummary_List(new PopupAgentSummaryListModel() {
                            //    pView = _GridView,
                            //    pDataSet = new List<object>(_PopBAmountByCurrCodeRp.wLst),
                            //    pTitle = Lang.txtDetailInfo,
                            //    pAgentCodeIn = AgentCodeIn,
                            //    pYear = UcTopDateVM.wYear,
                            //    pMonth = UcTopDateVM.wMonth,
                            //    pCompNo = UcCompAllStatusVM.wCompNo,
                            //    pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                            //    pLocation = UcCompAllStatusVM.wLocation,
                            //    pPage = _pPage
                            //});
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopBAmountByCurrCodeRp.msg);
                    }

                    #endregion "PopCS_CA_ChipTran"

                    break;
                case "PopCS_CA_Chip_Discount":

                    #region "PopCS_CA_Chip_Discount"

                    GetAgentSummary_BAmountByCurrCodeRp _PopBAmountByCurrCode_disRp =
                        __repository.GetAgentSummary_BAmountByCurrCode(new GetAgentSummary_BAmountByCurrCodeRt() {
                            pAgentCodeIn = AgentCodeIn,
                            pYear = UcTopDateVM.wYear,
                            pMonth = UcTopDateVM.wMonth,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                            pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                            pLocation = UcCompAllStatusVM.wLocation
                        });
                    if (((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode != "HKD")
                        _GridView.Columns.Add(_Col_wChip_DiscountHKD);

                    if (_PopBAmountByCurrCode_disRp.msg == "OK") {
                        if (_PopBAmountByCurrCode_disRp.wRecordCount > 0) {
                            CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "",
                            new PopupAgentSummaryListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_PopBAmountByCurrCode_disRp.wLst.Where(q => q.wBChip_Discount != 0 || q.wBChip_DiscountHKD != 0)),
                                pHeaderSet = new List<object>(_PopBAmountByCurrCode_disRp.wLst.GroupBy(x => new {
                                    x.wLocation,
                                    x.wCurrCName
                                }).Select(a => new GetAgentSummary_BAmountByCurrCodeResult {
                                    wLocation = a.Key.wLocation,
                                    wCurrCName = a.Key.wCurrCName,
                                    //wBChip_Win = a.Sum(b => b.wBChip_Win),
                                    //wBChip_Store = a.Sum(b => b.wBChip_Store),
                                    wBChip_Discount = a.Sum(b => b.wBChip_Discount),
                                    //wBAmountHKD = a.Sum(b => b.wBAmountHKD),
                                    wBChip_DiscountHKD = a.Sum(b => b.wBChip_DiscountHKD),
                                    wIsSelected = false,
                                    wSubList = _PopBAmountByCurrCode_disRp.wLst.Where(x => (x.wLocation == a.Key.wLocation) && (x.wCurrCName == a.Key.wCurrCName)).ToList()

                                })),
                                pTitle = Lang.txtDetailInfo,
                                pAgentCodeIn = AgentCodeIn,
                                pYear = UcTopDateVM.wYear,
                                pMonth = UcTopDateVM.wMonth,
                                pCompNo = UcCompAllStatusVM.wCompNo,
                                pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                                pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                                pLocation = UcCompAllStatusVM.wLocation,
                                pPage = _pPage
                            },
                            true, ActionType.INSERT);

                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopBAmountByCurrCode_disRp.msg);
                    }

                    #endregion "PopCS_CA_Chip_Discount"

                    break;

                case "PopCS_CA_ChipTranI":
                    #region Old
                    //GetChipTranRp _PopChipTranRp =
                    //    __repository.GetChipTran(new GetChipTranRt() {
                    //        pAgentCodeIn = AgentCodeIn,
                    //        pCompNo = UcCompAllStatusVM.wCompNo,
                    //        pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                    //        pType = char.Parse(_pValue),
                    //        pLocation = UcCompAllStatusVM.wLocation,
                    //        pIsInternal = "Y",
                    //        pIsIncForeignGrp = "Y",
                    //        bPageNum = 1,
                    //        bPageSize = int.MaxValue
                    //    });
                    //if (_PopChipTranRp.msg == "OK") {
                    //    if (_PopChipTranRp.wRecordCount > 0) {
                    //        CreatePopup_List(new PopupListModel() {
                    //            pView = _GridView,
                    //            pDataSet = new List<object>(_PopChipTranRp.wLst),
                    //            pTitle = Lang.txtDetailInfo
                    //        });
                    //    }
                    //    else {
                    //        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    //    }
                    //}
                    //else {
                    //    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopChipTranRp.msg);
                    //}
                    #endregion Old

                    #region "PopCS_CA_ChipTran"

                    _pRecord.ToString();
                    GetChipTranByCompRp _PopGetChipTranByCompRp =
                        __repository.GetChipTranByComp(new GetChipTranByCompRt() {
                            pAgentCodeIn = AgentCodeIn,
                            pYearMth = UcTopDateVM.wYearMth,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                            pLocationGrp = UcCompAllStatusVM.SelectedLocation.wLocationGrp,
                            pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode
                        });
                    if (((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode != "HKD")
                        _GridView.Columns.Add(_Col_wIAmountHKD);
                    if (_PopGetChipTranByCompRp.msg == "OK") {
                        if (_PopGetChipTranByCompRp.wRecordCount > 0) {
                            CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "",
                            new PopupAgentSummaryListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_PopGetChipTranByCompRp.wLst),
                                pTitle = Lang.txtDetailInfo,
                                pAgentCodeIn = AgentCodeIn,
                                pYear = UcTopDateVM.wYear,
                                pMonth = UcTopDateVM.wMonth,
                                pCompNo = UcCompAllStatusVM.wCompNo,
                                pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                                pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                                pLocation = UcCompAllStatusVM.wLocation,
                                pPage = _pPage
                            },
                            true, ActionType.INSERT);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopGetChipTranByCompRp.msg);
                    }

                    #endregion "PopCS_CA_ChipTran"

                    break;

                case "PopCS_CA_IOUPenalty":

                    #region "PopCS_CA_IOUPenalty"

                    _pRecord.ToString();

                    GetIOUPenalty_Grp_AgentTypeRp _PopIOUPenalty_Grp_AgentTypeRp =
                        __repository.GetIOUPenalty_Grp_AgentType(new GetIOUPenalty_Grp_AgentTypeRt() {
                            pAgentCodeIn = AgentCodeIn,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                            pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                            pLocation = UcCompAllStatusVM.wLocation,
                            pIOURid = 0,
                            pOutStandOnly = "Y",
                            pMtype = ""
                        });

                    if (_PopIOUPenalty_Grp_AgentTypeRp.msg == "OK") {
                        if (_PopIOUPenalty_Grp_AgentTypeRp.wLst.Count() > 0) {
                            CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "",
                            new PopupAgentSummaryListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_PopIOUPenalty_Grp_AgentTypeRp.wLst),
                                pTitle = Lang.txtDetailInfo,
                                pAgentCodeIn = AgentCodeIn,
                                pYear = UcTopDateVM.wYear,
                                pMonth = UcTopDateVM.wMonth,
                                pCompNo = UcCompAllStatusVM.wCompNo,
                                pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                                pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                                pLocation = UcCompAllStatusVM.wLocation,
                                pPage = _pPage
                            },
                            true, ActionType.INSERT);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopIOUPenalty_Grp_AgentTypeRp.msg);
                    }

                    #endregion "PopCS_CA_IOUPenalty"

                    break;

                case "PopCS_CA_HoldChipAmt":

                    #region "PopCS_CA_HoldChipAmt"

                    GetAgentSummary_HoldChipAmtByCurrCodeRp _PopHoldChipAmtByCurrCodeRp =
                        __repository.GetAgentSummary_HoldChipAmtByCurrCode(new GetAgentSummary_HoldChipAmtByCurrCodeRt() {
                            pAgentCodeIn = AgentCodeIn,
                            pYear = UcTopDateVM.wYear,
                            pMonth = UcTopDateVM.wMonth,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                            pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                            pLocation = UcCompAllStatusVM.wLocation
                        });
                    if (((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode != "HKD")
                        _GridView.Columns.Add(_Col_wHoldChipAmtHKD);
                    if (_PopHoldChipAmtByCurrCodeRp.msg == "OK") {
                        if (_PopHoldChipAmtByCurrCodeRp.wRecordCount > 0) {
                            CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "",
                            new PopupAgentSummaryListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_PopHoldChipAmtByCurrCodeRp.wLst),
                                pTitle = Lang.txtDetailInfo,
                                pAgentCodeIn = AgentCodeIn,
                                pYear = UcTopDateVM.wYear,
                                pMonth = UcTopDateVM.wMonth,
                                pCompNo = UcCompAllStatusVM.wCompNo,
                                pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                                pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                                pLocation = UcCompAllStatusVM.wLocation,
                                pPage = _pPage
                            },
                            true, ActionType.INSERT);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopHoldChipAmtByCurrCodeRp.msg);
                    }

                    #endregion "PopCS_CA_HoldChipAmt"

                    break;

                case "PopCS_CA_IOU":

                    #region "PopCS_CA_IOU"

                    string _seleCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode;
                    if (_seleCurrCode == "") {
                        CreatePopup_List(new PopupListModel() {
                            pView = _GridView,
                            pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(AgentCodeIn, 'Y', "ALL", "ALL").wLst),
                            pTitle = Lang.txtDetailInfo
                        });
                    } else {
                        _pRecord.ToString();
                        GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRp _PopIOUStatusRp =
                            __repository.GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode(new GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRt() {
                                pAgentCodeIn = AgentCodeIn,
                                pIsUpAgent = "Y",
                                pCurrCode = _seleCurrCode
                            });
                        if (_PopIOUStatusRp.msg == "OK" && _PopIOUStatusRp != null) {
                            if (_PopIOUStatusRp.wRecordCount > 0) {
                                if (_PopIOUStatusRp.wLst.Count() > 0) {
                                    CreatePopup_List(new PopupListModel() {
                                        pView = _GridView,
                                        pDataSet = new List<object>(_PopIOUStatusRp.wLst.ToList()),
                                        pTitle = Lang.txtDetailInfo
                                    });
                                } else {
                                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                                }
                            } else {
                                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            }
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopIOUStatusRp.msg);
                        }
                    }
                    /*
                    _pRecord.ToString();
                    GetAgentSummary_IOUStatusDtl2Rp _PopIOUStatusRp =
                        __repository.GetAgentSummary_IOUStatusDtl2(new GetAgentSummary_IOUStatusDtl2Rt() {
                            pAgentCodeIn = AgentCodeIn,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            pTranType = "",
                            pWithDownLv = "Y",
                            pIsExpire = "N",
                            pShow2ndShareIOU = "Y",
                            pIOUType = "", //"IOU"
                            pYear = UcTopDateVM.wYear,
                            pMonth = UcTopDateVM.wMonth,
                            pLocation = UcCompAllStatusVM.wLocation
                        });
                    if (_PopIOUStatusRp.msg == "OK") {
                        if (_PopIOUStatusRp.wRecordCount > 0) {
                            //過濾wCurrCode,再popup
                            string _currCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode;
                            List<GetAgentSummary_IOUStatusDtl2Result> _iouStatusDtl1List = _PopIOUStatusRp.wLst.Where(c => c.wCurrCode == _currCode || string.IsNullOrEmpty(_currCode)).ToList();
                            if (_iouStatusDtl1List.Count() > 0) {
                                CreatePopup_List(new PopupListModel() {
                                    pView = _GridView,
                                    pDataSet = new List<object>(_iouStatusDtl1List),
                                    pTitle = Lang.txtDetailInfo
                                });
                            } else {
                                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            }
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopIOUStatusRp.msg);
                    }
                    */

                    #endregion "PopCS_CA_IOU"

                    break;

                case "PopCS_CA_IOU_P":

                    #region "PopCS_CA_IOU_P"
                    string _curr = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode;
                    if (_curr == "") {
                        CreatePopup_List(new PopupListModel() {
                            pView = _GridView,
                            pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(AgentCodeIn, 'N', "ALL", "ALL").wLst),
                            pTitle = Lang.txtDetailInfo
                        });
                    } else {
                        _pRecord.ToString();
                        GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRp _PopIOUStatusRp =
                            __repository.GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode(new GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRt() {
                                pAgentCodeIn = AgentCodeIn,
                                pIsUpAgent = "N",
                                pCurrCode = _curr
                            });
                        if (_PopIOUStatusRp.msg == "OK" && _PopIOUStatusRp != null) {
                            if (_PopIOUStatusRp.wRecordCount > 0) {
                                if (_PopIOUStatusRp.wLst.Count() > 0) {
                                    CreatePopup_List(new PopupListModel() {
                                        pView = _GridView,
                                        pDataSet = new List<object>(_PopIOUStatusRp.wLst.ToList()),
                                        pTitle = Lang.txtDetailInfo
                                    });
                                } else {
                                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                                }
                            } else {
                                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            }
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopIOUStatusRp.msg);
                        }
                    }
                    #endregion "PopCS_CA_IOU_P"

                    break;

                case "PopCS_CA_Exp":

                    #region "PopCS_CA_Exp"

                    _pRecord.ToString();
                    GetExpTranByAgentCageRp _PopCAExpRp =
                        __repository.GetExpTranByAgentCage(new GetExpTranByAgentCageRt() {
                            pAgentCodeIn = AgentCodeIn,
                            pCageCodeIn = string.IsNullOrEmpty(UcCompAllStatusVM.wCageCodeIn) ? "" : UcCompAllStatusVM.wCageCodeIn,
                            pExpGroup = "",
                            pExpType = "",
                            pCardCodeIn = "",
                            pYearMth = UcTopDateVM.wYearMth,
                            pLineGrp = LoginInfo.wLineGrp,
                            pExcludePrePayCard = "",
                            pLocationGrp = ""
                        });
                    if (_PopCAExpRp.msg == "OK") {
                        if (_PopCAExpRp.wRecordCount > 0) {
                            //過濾wCurrCode,再popup
                            string _currCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode;
                            string _strExtent = string.Format("pReport={0}&pLineGrp={1}&pCompNo={2}&pAgentCodeIn={3}&bCageCodeIn={4}&pYearMth={5}",
                                                "rRptVwExpTranByAgentCage",
                                                LoginInfo.wLineGrp,
                                                UcCompAllStatusVM.wCompNo,
                                                AgentCodeIn,
                                                string.IsNullOrEmpty(UcCompAllStatusVM.wCageCodeIn) ? "" : UcCompAllStatusVM.wCageCodeIn,
                                                UcTopDateVM.wYearMth);

                            List<GetExpTranByAgentCageResult> _expTranList = _PopCAExpRp.wLst.Where(c => c.wCurCode == _currCode || string.IsNullOrEmpty(_currCode))
                                                                                            .OrderByDescending(o => o.wDate)
                                                                                            .ThenByDescending(d => d.wVoucherDt)
                                                                                            .ThenByDescending(d => d.wRoomBookDt)
                                                                                            .ThenByDescending(d => d.wRoomCheckInDt)
                                                                                            .ThenByDescending(d => d.wRoomDeptDt)
                                                                                            .ToList();
                            if (_expTranList.Count() > 0) {
                                CreatePopup_List(new PopupListModel() {
                                    pView = _GridView,
                                    pDataSet = new List<object>(_expTranList),
                                    pTitle = Lang.txtDetailInfo,
                                    pStrExtend = _strExtent
                                });
                            } else {
                                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            }
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopCAExpRp.msg);
                    }

                    #endregion "PopCS_CA_Exp"

                    break;

                case "PopCS_CA_Rolling":

                    #region "PopCS_CA_Rolling"
                    #region Old
                    //GetRollChkSum_ByCurrCodeRp _rollChkSumRp =
                    //    __repository.GetRollChkSum_ByCurrCode(new GetRollChkSum_ByCurrCodeRt() {
                    //        pAgentCodeIn = AgentCodeIn,
                    //        pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                    //        pYear = UcTopDateVM.wYear,
                    //        pMonth = UcTopDateVM.wMonth,
                    //        pLocation = UcCompAllStatusVM.wLocation,
                    //        pCompNo = UcCompAllStatusVM.wCompNo
                    //    });
                    //if (_rollChkSumRp.msg == "OK") {
                    //    if (_rollChkSumRp.wRecordCount > 0) {
                    //        CreatePopup_List(new PopupListModel() {
                    //            pView = _GridView,
                    //            pDataSet = new List<object>(_rollChkSumRp.wLst),
                    //            pTitle = Lang.txtDetailInfo
                    //        });
                    //    }
                    //    else {
                    //        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    //    }
                    //}
                    //else {
                    //    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rollChkSumRp.msg);
                    //}
                    #endregion Old

                    GetAgentSummary_RollingAmtByCompRp _PopRollingAmtByCompRp =
                        __repository.GetAgentSummary_RollingAmtByComp(new GetAgentSummary_RollingAmtByCompRt() {
                            pAgentCodeIn = AgentCodeIn,
                            pYearMth = UcTopDateVM.wYearMth,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                            pLocationGrp = UcCompAllStatusVM.SelectedLocation.wLocationGrp,
                            pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                            pWithHiddenPlay = wIsHiddenPlay_CA
                        });
                    if (((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode != "HKD")
                        _GridView.Columns.Add(_Col_wRollAmtHKD);
                    if (_PopRollingAmtByCompRp.msg == "OK") {
                        if (_PopRollingAmtByCompRp.wRecordCount > 0) {
                            CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "",
                            new PopupAgentSummaryListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_PopRollingAmtByCompRp.wLst),
                                pTitle = Lang.txtDetailInfo,
                                pAgentCodeIn = AgentCodeIn,
                                pYear = UcTopDateVM.wYear,
                                pMonth = UcTopDateVM.wMonth,
                                pCompNo = UcCompAllStatusVM.wCompNo,
                                pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                                pLocation = UcCompAllStatusVM.wLocation,
                                pPage = _pPage,
                                pWithHiddenPlay = wIsHiddenPlay_CA
                            },
                            true, ActionType.INSERT);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopRollingAmtByCompRp.msg);
                    }

                    #endregion "PopCS_CA_Rolling"

                    break;

                case "PopCS_CA_Rolling_Instant":

                    #region "PopCS_CA_Rolling_Instant"

                    GetAgentSummary_RollingAmtByComp_InstantRp _PopRollingAmtByComp_InstantRp =
                        __repository.GetAgentSummary_RollingAmtByComp_Instant(new GetAgentSummary_RollingAmtByComp_InstantRt() {
                            pAgentCodeIn = AgentCodeIn,
                            pYearMth = UcTopDateVM.wYearMth,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                            pLocationGrp = UcCompAllStatusVM.SelectedLocation.wLocationGrp,
                            pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode
                        });
                    if (((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode != "HKD")
                        _GridView.Columns.Add(_Col_wRollAmtHKD);
                    if (_PopRollingAmtByComp_InstantRp.msg == "OK") {
                        if (_PopRollingAmtByComp_InstantRp.wRecordCount > 0) {
                            CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "",
                            new PopupAgentSummaryListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_PopRollingAmtByComp_InstantRp.wLst),
                                pTitle = Lang.txtDetailInfo,
                                pAgentCodeIn = AgentCodeIn,
                                pYear = UcTopDateVM.wYear,
                                pMonth = UcTopDateVM.wMonth,
                                pCompNo = UcCompAllStatusVM.wCompNo,
                                pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                                pLocation = UcCompAllStatusVM.wLocation,
                                pPage = _pPage
                            },
                            true, ActionType.INSERT);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopRollingAmtByComp_InstantRp.msg);
                    }

                    #endregion "PopCS_CA_Rolling_Instant"

                    break;

                case "PopGetAgentSummary_CustRatioDtl":

                    #region PopGetAgentSummary_CustRatioDtl

                    //CreatePopup(typeof(Agent.Popup.View.PopupByCageItemView),
                    //                    "",
                    //                    new ModelBase() { bMsg = "CustomerRatio", bAgentCodeIn = AgentCodeIn, bRefNo = __UcDateVM.wYearMth },
                    //                    true,
                    //                    ActionType.NONE);
                    _pRecord.ToString();
                    if (__agentTypeRatioRp.wLst != null) {
                        CreatePopup(typeof(Agent.Popup.View.PopupByCageItemView),
                            "",
                            new ModelBase() { bData = __agentTypeRatioRp, bMsg = "AgentTypeRatio" },
                            true,
                            ActionType.NONE);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                    #endregion PopGetAgentSummary_CustRatioDtl

                    break;

                case "PopPaymentMethod":

                    #region "PopPaymentMethod"

                    GetAgentSummary_PaymentSolutionRp _agentSummary_PaymentSolutionRp =
                        __repository.GetAgentSummary_PaymentSolution(new GetAgentSummary_PaymentSolutionRt() {
                            pAgentCodeIn = AgentCodeIn
                            ,
                            bPageSize = 999999
                            ,
                            bPageNum = 1
                        });
                    if (_agentSummary_PaymentSolutionRp.msg == "OK") {
                        if (_agentSummary_PaymentSolutionRp.wLst.Count() > 0) {
                            CreatePopup(typeof(View.Popup.PopupAgentListView), "",
                            new PopupAgentListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_agentSummary_PaymentSolutionRp.wLst),
                                pTitle = Lang.txtDetailInfo
                            },
                            true, ActionType.NONE);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _agentSummary_PaymentSolutionRp.msg);
                    }

                    #endregion "PopPaymentMethod"

                    break;

                case "PopPaymentMethodDtl":

                    #region "PopPaymentMethodDtl"

                    GetAgentSummary_PaymentSolutionRp _agentSummary_PaymentSolutionDtlRp =
                        __repository.GetAgentSummary_PaymentSolution(new GetAgentSummary_PaymentSolutionRt() {
                            pAgentCodeIn = AgentCodeIn
                        });
                    if (_agentSummary_PaymentSolutionDtlRp.msg == "OK") {
                        if (_agentSummary_PaymentSolutionDtlRp.wLst.Count() > 0) {
                            CreatePopup_List(new PopupListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_agentSummary_PaymentSolutionDtlRp.wLst),
                                pTitle = Lang.txtDetailInfo
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _agentSummary_PaymentSolutionDtlRp.msg);
                    }

                    #endregion "PopPaymentMethodDtl"

                    break;

                case "PopupGetAgentComm":

                    #region "PopupGetAgentComm"
                    _pRecord.ToString();

                    GetAgentCommDrinkDtl_AgentRp _GetAgentCommDrinkDtl_AgentRp =
                        __repository.GetAgentCommDrinkDtl_Agent(new GetAgentCommDrinkDtl_AgentRt() {
                            pAgentCodeIn = AgentCodeIn,
                            pYearMth = UcCreditDescVM.UcDateVM.wYearMth,
                            pCurrCode = ((Base.BaseService.GetAgentPointAndCommByYearMthResult)_pRecord).wCurrCode,
                            pType = ""
                        });
                    if (_GetAgentCommDrinkDtl_AgentRp.msg == "OK") {
                        if (_GetAgentCommDrinkDtl_AgentRp.wLst.Count() > 0) {
                            CreatePopup_List(new PopupListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_GetAgentCommDrinkDtl_AgentRp.wLst),
                                pTitle = Lang.txtDetailInfo
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _GetAgentCommDrinkDtl_AgentRp.msg);
                    }

                    #endregion "PopupGetAgentComm"

                    break;

                case "PopupGetAgentSharePoint":

                    #region "PopupGetAgentSharePoint"
                    _pRecord.ToString();

                    GetAgentCommDrinkDtl_AgentRp _GetAgentSharePointRp =
                        __repository.GetAgentCommDrinkDtl_Agent(new GetAgentCommDrinkDtl_AgentRt() {
                            pAgentCodeIn = AgentCodeIn,
                            pYearMth = UcCreditDescVM.UcDateVM.wYearMth,
                            pCurrCode = ((Base.BaseService.GetAgentPointAndCommByYearMthResult)_pRecord).wCurrCode,
                            pType = "0"
                        });
                    if (_GetAgentSharePointRp.msg == "OK") {
                        if (_GetAgentSharePointRp.wLst.Count() > 0) {
                            CreatePopup_List(new PopupListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_GetAgentSharePointRp.wLst),
                                pTitle = Lang.txtDetailInfo
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _GetAgentSharePointRp.msg);
                    }

                    #endregion "PopupGetAgentSharePoint"

                    break;

                case "PopupGetAgentNonSharePoint":

                    #region "PopupGetAgentNonSharePoint"
                    _pRecord.ToString();

                    GetAgentCommDrinkDtl_AgentRp _GetAgentNonSharePointRp =
                        __repository.GetAgentCommDrinkDtl_Agent(new GetAgentCommDrinkDtl_AgentRt() {
                            pAgentCodeIn = AgentCodeIn,
                            pYearMth = UcCreditDescVM.UcDateVM.wYearMth,
                            pCurrCode = ((Base.BaseService.GetAgentPointAndCommByYearMthResult)_pRecord).wCurrCode,
                            pType = "1"
                        });
                    if (_GetAgentNonSharePointRp.msg == "OK") {
                        if (_GetAgentNonSharePointRp.wLst.Count() > 0) {
                            CreatePopup_List(new PopupListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_GetAgentNonSharePointRp.wLst),
                                pTitle = Lang.txtDetailInfo
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _GetAgentNonSharePointRp.msg);
                    }

                    #endregion "PopupGetAgentNonSharePoint"

                    break;

                //case "PopGetExpTranByAgentCage_Int":
                //    _pRecord.ToString();
                //    CreatePopup(typeof(Agent.Popup.View.PopupByCageItemView),
                //                        "",
                //                        new ExpTranModel() { bMsg = "ExpBF", bAgentCodeIn = AgentCodeIn, pCardCodeIn = ((GetAgentCardInfoResult)_pRecord).wCardCodeIn, pYearMth = UcMCardDateVM.wYearMth, pCardExpType = "I" },
                //                        true,
                //                        ActionType.NONE);
                //    break;

                //case "PopGetExpTranByAgentCage_Ext":
                //    CreatePopup(typeof(Agent.Popup.View.PopupByCageItemView),
                //                        "",
                //                        new ExpTranModel() { bMsg = "ExpBF", bAgentCodeIn = AgentCodeIn, pCardCodeIn = ((GetAgentCardInfoResult)_pRecord).wCardCodeIn, pYearMth = UcMCardDateVM.wYearMth, pCardExpType = "E" },
                //                        true,
                //                        ActionType.NONE);
                //  break;
                case "PopGetExpTranByAgentCage_Int":
                case "PopGetExpTranByAgentCage_Ext":
                    GetExpTranSummaryByAgentCageRp _rp1 =
                        __repository.GetExpTranSummaryByAgentCage(new GetExpTranSummaryByAgentCageRt() {
                            pAgentCodeIn = AgentCodeIn,
                            pCardCodeIn = ((GetAgentCardInfoResult)_pRecord).wCardCodeIn,
                            pExpGroup = "UO",
                            pExpType = _pPage == "PopGetExpTranByAgentCage_Int" ? "I" : "E",
                            pLineGrp = LoginInfo.wLineGrp,
                            pYearMth = UcMCardDateVM.wYearMth,
                            pLocationGrp = "",
                            pExcludePrePayCard = "",
                            pCageCodeIn = ""
                        });

                    if (_rp1.msg == "OK") {
                        if (_rp1.wRecordCount > 0) {
                            CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "",
                            new PopupAgentSummaryListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_rp1.wLst),
                                pTitle = Lang.txtDetailInfo,
                                pAgentCodeIn = AgentCodeIn,
                                pPage = _pPage,
                                pExpGroup = "UO",
                                pExpType = _pPage == "PopGetExpTranByAgentCage_Int" ? "I" : "E",
                                pYearMth = UcMCardDateVM.wYearMth,
                                pCardCodeIn = ((GetAgentCardInfoResult)_pRecord).wCardCodeIn
                            },
                            true, ActionType.INSERT);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp1.msg);
                    }
                    break;
                case "PopGetSunPosExpTranSummaryByAgentCage_Int":
                case "PopGetSunPosExpTranSummaryByAgentCage_Ext":
                    GetSunPosExpTranSummaryByAgentCageRp _getSunPosExpTranSummaryByAgentCageRp =
                        __repository.GetSunPosExpTranSummaryByAgentCage(new GetSunPosExpTranSummaryByAgentCageRt() {
                            pAgentCodeIn = AgentCodeIn,
                            pAgentCodeIn_Auth = ((GetSunPosExpTranListResult)_pRecord).wAgentCodeIn_Auth,
                            pExpType = _pPage == "PopGetSunPosExpTranSummaryByAgentCage_Int" ? "I" : "E",
                            pYearMth = UcSunPosExpDateVM.wYearMth,
                            pLineGrp = LoginInfo.wLineGrp
                        });

                    if (_getSunPosExpTranSummaryByAgentCageRp.msg == "OK") {
                        if (_getSunPosExpTranSummaryByAgentCageRp.wRecordCount > 0) {
                            CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "",
                            new PopupAgentSummaryListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_getSunPosExpTranSummaryByAgentCageRp.wLst),
                                pTitle = Lang.txtDetailInfo,
                                pAgentCodeIn = AgentCodeIn,
                                pPage = _pPage,
                                pAgentCodeIn_Auth = ((GetSunPosExpTranListResult)_pRecord).wAgentCodeIn_Auth,
                                pExpType = _pPage == "PopGetSunPosExpTranSummaryByAgentCage_Int" ? "I" : "E",
                                pYearMth = UcSunPosExpDateVM.wYearMth
                            },
                            true, ActionType.INSERT);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _getSunPosExpTranSummaryByAgentCageRp.msg);
                    }
                    break;

                case "PopBFDrink":
                    #region "PopBFDrink"
                    string[] ValueStr = _pValue.Split('_');

                    // 0 = @pPointType, 1 = @pItemGrp, 2 = @pExpGroup, 3 = @pDrinkGrp, 4 = @pCurrCode, 5 = @pLocationGrp
                    string _PointType = ValueStr[0];
                    switch (_PointType) {
                        case "TELEBET":
                            _PointType = "TELEBET_POINT";
                            break;
                        case "MTHINT":
                            _PointType = "MTHINT_POINT";
                            break;
                        case "WYNN":
                            _PointType = "WYNN_POINT";
                            break;
                        case "WYNNNONSHARE":
                            _PointType = "WYNN_NONSHARE_POINT";
                            break;
                    }
                    string _ItemGrp = ValueStr[1];
                    string _ExpGroup = ValueStr[2];
                    int _DrinkGrp = Convert.ToInt32(ValueStr[3]);
                    string _CurrCode = ValueStr[4];
                    string _LocationGrp = ValueStr[5]; //菲律賓特殊處理 傳過去philip 獲取的是philip01和philip02

                    GetExpenseDtl_BFRp _GetExpenseDtl_BFRp = __repository.GetExpenseDtl_BF(
                            new GetExpenseDtl_BFRt() {
                                pYearMth = UcCreditDescVM.UcDateVM.wYearMth,
                                pAgentCodeIn = AgentCodeIn,
                                pPointType = _PointType,
                                pItemGrp = _ItemGrp,
                                pExpGroup = _ExpGroup,
                                pDrinkGrp = _DrinkGrp,
                                pCurrCode = _CurrCode,
                                pLocationGrp = _LocationGrp
                            }
                        );
                    //Check is 前累積分
                    bool _isBFDrink = _PointType == "NORMAL" && _ItemGrp == "DRINK" && _ExpGroup == "" ? true : false;

                    if (_GetExpenseDtl_BFRp.msg == "OK") {
                        /*注：查數易有數據，但Popup沒數據，是正常的
                           Q: 查數易匯總有數據，但Poup沒數據.
                                查數易(戶口AA1)-- > 積分概況
                                 週期 201405
                                匯總來自eSettleTranDtl_TryRun有記錄
                                 select wBFDrink,*FROM eSettleTranDtl_TryRun e
                                    where e.wAgentCodeIn = '1000010180' and wTranType = 'H' and wSettleTranNo = '10_201405_M' and wBFDrink > 0

                                Popup來自 eBFTran ，沒記錄
                                select* From eBFTran e where e.wAgentCodeIn = '1000010180' and wSettleTranNo = '10_201405_M' and wItemGrp = 'DRINK'
                          A(from marco): 係正常, 因為try run 係唔落 eBFTran, 只有真月結先會有 (我意思係當月所得 及 當月所扣都係真月結先會 gen 落 eBFTran)
                                        可能要提示番, Popup顯視為未做月結前
                      */
                        if (_GetExpenseDtl_BFRp.wLst.Count() > 0 || _isBFDrink) {
                            string _title = Lang.txtDetailInfo;
                            // if (_pRecord is UcCreditDescViewModel) {
                            //   UcCreditDescViewModel _ucDreditDesc = _pRecord as UcCreditDescViewModel;
                            //if (_ucDreditDesc != null && _ucDreditDesc.FDBS_BFDrink != null) {
                            //    RollsMary.Base.BaseService.GetFoodDrinkBalSummaryResult _drinkResult = _ucDreditDesc.FDBS_BFDrink as RollsMary.Base.BaseService.GetFoodDrinkBalSummaryResult;
                            //    if (_drinkResult != null) {
                            //        decimal? _drinkValue = null;
                            //        //aust01_AUD_0,kor01_KRW_0,aust01_AUD_0,kor01_KRW_0
                            //        switch (_pValue) {
                            //            case "mac01_HKD_0":
                            //                _drinkValue = _drinkResult.wHKD;
                            //                break;

                            //            case "mac01_HKD_1":
                            //                _drinkValue = _drinkResult.wHKD_NonShare;
                            //                break;

                            //            case "philip_PHP_0":
                            //                _drinkValue = _drinkResult.wPHP;
                            //                break;

                            //            case "aust01_AUD_0":
                            //                _drinkValue = _drinkResult.wAUD;
                            //                break;

                            //            case "kor01_KRW_0":
                            //                _drinkValue = _drinkResult.wKRW;
                            //                break;

                            //            default:
                            //                break;
                            //        }

                            //        if (_drinkValue != null) {
                            //            _title = Lang.txtPopBFDrinkTitle + _drinkValue.Value.ToString(ConstantString.STR_AMT_FORMAT);
                            //        }
                            //    }
                            //}

                            CreatePopup_List(new PopupListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_GetExpenseDtl_BFRp.wLst),
                                pTitle = _title
                            });
                            //} else {
                            //    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            //}
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _GetExpenseDtl_BFRp.msg);
                    }

                    #endregion "PopBFDrink"
                    break;
                case "PopEXPDrink":
                    #region "PopEXPDrink"
                    string[] EXPValueStr = _pValue.Split('_');

                    // 0 = @pExpGroup, 1 = @pDrinkGrp, 2 = @pCurrCode, 3 = @pLocationGrp

                    string _ExpGroup_EXP = EXPValueStr[0];
                    int _DrinkGrp_EXP = Convert.ToInt32(EXPValueStr[1]);
                    string _CurrCode_EXP = EXPValueStr[2];
                    string _LocationGrp_EXP = EXPValueStr[3]; //菲律賓特殊處理 傳過去philip 獲取的是philip01和philip02

                    GetExpenseDtl_EXPRp _GetExpenseDtl_EXPRp = __repository.GetExpenseDtl_EXP(
                            new GetExpenseDtl_EXPRt() {
                                pYearMth = UcCreditDescVM.UcDateVM.wYearMth,
                                pAgentCodeIn = AgentCodeIn,
                                pExpGroup = _ExpGroup_EXP,
                                pDrinkGrp = _DrinkGrp_EXP,
                                pCurrCode = _CurrCode_EXP,
                                pLocationGrp = _LocationGrp_EXP
                            }
                        );

                    if (_GetExpenseDtl_EXPRp.msg == "OK") {
                        if (_GetExpenseDtl_EXPRp.wLst.Count() > 0) {
                            string _title = Lang.txtDetailInfo;

                            CreatePopup_List(new PopupListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_GetExpenseDtl_EXPRp.wLst),
                                pTitle = _title
                            });
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _GetExpenseDtl_EXPRp.msg);
                    }

                    #endregion "PopEXPDrink"
                    break;
                case "PopCurrMTHDrink":
                    #region "PopCurrMTHDrink"
                    string[] CurrMTHValueStr = _pValue.Split('_');

                    // 0 = @pIsTelbRolling, 1 = @pDrinkGrp, 2 = @pCurrCode, 3 = @pLocationGrp

                    string _IsTelbRolling_CurrMTH = CurrMTHValueStr[0];
                    int _DrinkGrp_CurrMTH = Convert.ToInt32(CurrMTHValueStr[1]);
                    string _CurrCode_CurrMTH = CurrMTHValueStr[2];
                    string _LocationGrp_CurrMTH = CurrMTHValueStr[3]; //菲律賓特殊處理 傳過去philip 獲取的是philip01和philip02

                    GetExpenseDtl_CurrMTHRp GetExpenseDtl_CurrMTHRp = __repository.GetExpenseDtl_CurrMTH(
                            new GetExpenseDtl_CurrMTHRt() {
                                pYearMth = UcCreditDescVM.UcDateVM.wYearMth,
                                pAgentCodeIn = AgentCodeIn,
                                pIsTelbRolling = _IsTelbRolling_CurrMTH,
                                pDrinkGrp = _DrinkGrp_CurrMTH,
                                pCurrCode = _CurrCode_CurrMTH,
                                pLocationGrp = _LocationGrp_CurrMTH
                            }
                        );

                    if (GetExpenseDtl_CurrMTHRp.msg == "OK") {
                        if (GetExpenseDtl_CurrMTHRp.wLst.Count() > 0) {
                            string _title = Lang.txtDetailInfo;

                            CreatePopup_List(new PopupListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(GetExpenseDtl_CurrMTHRp.wLst),
                                pTitle = _title
                            });
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + GetExpenseDtl_CurrMTHRp.msg);
                    }
                    #endregion "PopCurrMTHDrink"
                    break;
                case "PopupDLAgentExpCredit":
                    LoadDLAgentExpCreditPopup(_GridView);
                    break;

                case "Dev_PopCS_CI_wTTLIOUPenalty":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(_pValue, 'Y', "IOU", SelectedCurrency).wLst),
                        pTitle = Lang.txtDetailInfo
                    });

                    break;

                case "Dev_PopCS_CI_wTTLIOUPenalty_F":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(_pValue, 'Y', "F", SelectedCurrency).wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_wTTLIOUPenalty_Y":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(_pValue, 'Y', "Y", SelectedCurrency).wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_wIOUPenalty":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(_pValue, 'N', "IOU", SelectedCurrency).wLst),
                        pTitle = Lang.txtDetailInfo
                    });

                    break;
                case "Dev_PopCS_CI_wTTLIOUPenalty_CH"://OP#38950 個人借貸Popup要特別處理
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(_pValue, 'Y', "CH", SelectedCurrency).wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_wIOUPenalty_CH"://OP#38950 個人借貸Popup要特別處理
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(_pValue, 'N', "CH", SelectedCurrency).wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_wIOUPenalty_F":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(_pValue, 'N', "F", SelectedCurrency).wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_wIOUPenalty_Y":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(_pValue, 'N', "Y", SelectedCurrency).wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "PopTotCustCashChip":
                    GetCustomerBalChipTranDtlRp _rp = __repository.GetCustomerBalChipTranDtl(new GetCustomerBalChipTranDtlRt() {
                        pAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                        pCurrCode = ((GetCustomerChipTranInfoResult)_pRecord).wCurrCode
                    });
                    if (_rp.msg == "OK") {
                        List<GetCustomerBalChipTranDtlResult> _cbctdList = new List<GetCustomerBalChipTranDtlResult>(_rp.wLst);
                        _cbctdList = _cbctdList.Where(w => w.wTelBChip != 0).ToList();
                        CreatePopup_List(new PopupListModel() {
                            pView = _GridView,
                            pDataSet = new List<object>(_cbctdList),
                            pTitle = Lang.txtDetailInfo
                        });
                    }
                    break;
                case "PopTotCustWallet":
                    GetCustomerWalletInfoRp _rpCustWallet = __repository.GetCustomerWalletInfo(new GetCustomerWalletInfoRt() {
                        pAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                        pCustomerRid = 0,
                        pCurrCode = ((GetCustomerChipTranInfoResult)_pRecord).wCurrCode,
                        pType = ""
                    });
                    if (_rpCustWallet.msg == "OK") {
                        List<GetCustomerWalletInfoResult> _cwiList = new List<GetCustomerWalletInfoResult>(_rpCustWallet.wLst);
                        CreatePopup_List(new PopupListModel() {
                            pView = _GridView,
                            pDataSet = new List<object>(_cwiList),
                            pTitle = Lang.txtDetailInfo
                        });
                    }
                    break;
                case "PopWinLossEditLog":
                    GetCustWinLossTranLogRp _GetCustWinLossTranLogRp = __repository.GetCustWinLossTranLog(new GetCustWinLossTranLogRt() {

                        pCustWinLossTranRID = ((GetCustWinLossTranListResult)_pRecord).RowID
                    });

                    if (_GetCustWinLossTranLogRp.msg == "OK") {
                        CreatePopup_List(new PopupListModel() {
                            pView = _GridView,
                            pDataSet = new List<object>(_GetCustWinLossTranLogRp.wLst.ToList()),
                            pTitle = Lang.txtEditLog
                        });
                    }
                    break;

                case "PopMarkerCalculator":
                    CreatePopup(typeof(View.Popup.PopupMarkerCalculatorView), "", new ModelBase { bAgentCodeIn = this.AgentSummaryData.wAgentCodeIn },
                          true, ActionType.NONE, true, true, true, ScrollBarVisibility.Auto);
                    break;

                case "PopRemittance":
                    CreatePopup("RollsMary.Others.dll", "RollsMary.Others.View.RemittanceTranDtlView", ViewModelCode.REMITTANCETRANDTL, new ModelBase { bRowID = ((GetRemittanceTranListResult)_pRecord).RowID }, true, ActionType.NONE);
                    break;
                case "PopPrintCard":
                    CreatePopup(typeof(View.Popup.PopupAgentPrintCardView), "",
                    new PopupAgentPrintCardModel() {
                        pDataSet = new List<object>(pValue as object[]),
                        pView = _GridView,
                        pTitle = Lang.global_txtCardPrint,
                        pCardNo = ((GetAgentCardInfoResult)_pRecord).wCardNo,
                        pCardName = "",
                        pAgentCode = AgentSummaryData.wAgentCode_Src,
                        pPage = _pPage
                    },
                    true, ActionType.NONE);
                    break;

                case "PopTripPointView":
                    #region "PopTripPointView"
                    /* 2021 - 01 - 13 OP#42165, [新會籍] 行程積分 - PopUP */

                    GetExpenseDtl_BFRp _getAgentSummary_TripPoint = __repository.GetExpenseDtl_BF(
                        new GetExpenseDtl_BFRt() {
                            pYearMth = UcCreditDescVM.UcDateVM.wYearMth,
                            pAgentCodeIn = AgentCodeIn,
                            pPointType = "TRIP_POINT",
                            pItemGrp = "DRINK",
                            pExpGroup = "",
                            pDrinkGrp = 0,
                            pCurrCode = "",
                            pLocationGrp = ""
                        }
                    );

                    if (_getAgentSummary_TripPoint.msg == "OK") {
                        //if (_getAgentSummary_TripPoint.wLst.Count() > 0) {
                        //    CreatePopup(typeof(View.Popup.PopupAgentListView), "",
                        //        new PopupAgentListModel() {
                        //            pView = _GridView,
                        //            pDataSet = new List<object>(_getAgentSummary_TripPoint.wLst),
                        //            pTitle = Lang.txtDetailInfo
                        //        },
                        //    true, ActionType.NONE);
                        //} else {
                        //    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        //}

                        if (_getAgentSummary_TripPoint != null) {
                            CreatePopup(typeof(View.Popup.PopupAgentListView), "",
                                    new PopupAgentListModel() {
                                        pView = _GridView,
                                        pDataSet = new List<object>(_getAgentSummary_TripPoint.wLst),
                                        pTitle = Lang.txtDetailInfo
                                    },
                                true, ActionType.NONE);

                            if (_getAgentSummary_TripPoint.wLst.Count() == 0) {
                                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            }
                        }

                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _getAgentSummary_TripPoint.msg);
                    }

                    /* 2021 - 01 - 13 OP#42165, [新會籍] 行程積分 - PopUP End */
                    #endregion 

                    break;
            }
            #endregion Call Popup

            #region Define Dev GridColumn

            ObservableCollection<GridColumn> _DevGridCol = new ObservableCollection<GridColumn>();

            // Template
            //裏面綁定的是wAgentCode_Display
            GridColumn _Dev_Col_wAgentCode = new GridColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Dev_Template_AgentCode") as DataTemplate, Width = 200, Binding = new Binding("wAgentCode_Display") };
            //裏面綁定的是wAgentCode_Display,  但wAgentCodeIn參數為 wAgentCodeIn_Display
            GridColumn _Dev_Col_wAgentCodeIn_Display = new GridColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCodeIn_Display") as DataTemplate };
            //裏面綁定的是wAgentCode
            GridColumn _Dev_Col_wAgentCode_wAgentCode = new GridColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode_wAgentCode") as DataTemplate };
            GridColumn _Dev_Col_wDnAgentCode_wAgentCode = new GridColumn { Header = Lang.txtUnderAgent + Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_DnAgentCode") as DataTemplate };
            GridColumn _Dev_Col_wRefNo = new GridColumn { Header = Lang.wRefNo, CellTemplate = Application.Current.FindResource("Dev_Template_IOURefNo") as DataTemplate };
            GridColumn _Dev_Col_wRemark = new GridColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };
            GridColumn _Dev_Col_wResponse = new GridColumn { Header = Lang.wResponse, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };

            // Text
            GridColumn _Dev_Col_wCompName = new GridColumn { Header = Lang.wComp, Binding = new Binding("wCompName") };
            GridColumn _Dev_Col_wCompCName = new GridColumn { Header = Lang.wComp, Binding = new Binding("wCompCName") };
            GridColumn _Dev_Col_wCageCName = new GridColumn { Header = Lang.wComp, Binding = new Binding("wCageCName") };
            GridColumn _Dev_Col_wAgentCName = new GridColumn { Header = Lang.global_txtCName, Binding = new Binding("wAgentCName") };
            GridColumn _Dev_Col_wDnAgentCName = new GridColumn { Header = Lang.global_txtCName, Binding = new Binding("wDnAgentCName") };
            GridColumn _Dev_Col_wBorrower = new GridColumn { Header = Lang.global_txtBorrower, Binding = new Binding("wBorrower") };
            GridColumn _Dev_Col_wRealCustName = new GridColumn { Header = Lang.txtHasRealCustName, Binding = new Binding("wRealCustName") };
            GridColumn _Dev_Col_wCreditDay = new GridColumn { Header = Lang.txtNumOfDay, Binding = new Binding("wCreditDay") };
            GridColumn _Dev_Col_wDaysPassed = new GridColumn { Header = Lang.wDaysPassed, Binding = new Binding("wDaysPassed") };


            DataTemplate _Dev_Col_dt = new DataTemplate();
            FrameworkElementFactory _Dev_Col_factory = new FrameworkElementFactory(typeof(TextBlock));
            _Dev_Col_factory.SetBinding(TextBlock.TextProperty, new Binding("wDaysLeft"));//the second parameter should be bind
            _Dev_Col_factory.SetValue(TextBlock.ForegroundProperty, new Binding("wDaysLeft") { Converter = new SmallerRedElseGreenConverter(), ConverterParameter = 0 });
            _Dev_Col_dt.VisualTree = _Dev_Col_factory;
            GridColumn _Dev_Col_wDaysLeft = new GridColumn { Header = Lang.wDaysLeft, CellTemplate = _dt };

            GridColumn _Dev_Col_wUpdBy = new GridColumn { Header = Lang.wUpdBy, Binding = new Binding("wUpdBy") };
            GridColumn _Dev_Col_wUpdByCName = new GridColumn { Header = Lang.wUpdBy, Binding = new Binding("wUpdByCName") };
            GridColumn _Dev_Col_wRefNo_Text = new GridColumn { Header = Lang.wRefNo, Binding = new Binding("wRefNo") };
            GridColumn _Dev_Col_wDayIssueInterest = new GridColumn { Header = Lang.txtIssueInterestDate, Binding = new Binding("wDayIssueInterest") };
            GridColumn _Dev_Col_iouAgentCode = new GridColumn { Header = Lang.txtiouAgentCode, Binding = new Binding("wAgentCode_Display") };
            GridColumn _Dev_Col_iouAgentName = new GridColumn { Header = Lang.txtiouAgentName, Binding = new Binding("wAgentCName") };
            GridColumn _Dev_Col_wSite = new GridColumn { Header = Lang.txtArea, Binding = new Binding("wSite") };
            GridColumn _Dev_Col_wFreezeAgentCode = new GridColumn { Header = Lang.global_txtAgent, Binding = new Binding("wFreezeAgentCode") };
            GridColumn _Dev_Col_wFreezeAgentCName = new GridColumn { Header = Lang.global_txtCName, Binding = new Binding("wFreezeAgentCName") };
            GridColumn _Dev_Col_wDepositor = new GridColumn { Header = Lang.wDepositor, Binding = new Binding("wDepositor") };
            GridColumn _Dev_Col_wCustName = new GridColumn { Header = Lang.wCustName, Binding = new Binding("wCustName") };
            GridColumn _Dev_Col_wVoucherNo = new GridColumn { Header = Lang.wVoucherNo, Binding = new Binding("wVoucherNo") };
            GridColumn _Dev_Col_wRoomNo = new GridColumn { Header = Lang.wRoomNo, Binding = new Binding("wRoomNo") };
            GridColumn _Dev_Col_wExpTypeCode = new GridColumn { Header = Lang.wExpTypeCode, Binding = new Binding("wExpTypeCode") };
            GridColumn _Dev_Col_wExpDesc = new GridColumn { Header = Lang.wExpDesc, Binding = new Binding("wExpDesc") };
            GridColumn _Dev_Col_wUnit = new GridColumn { Header = Lang.wUnit, Binding = new Binding("wUnit") };
            GridColumn _Dev_Col_wRoomCfmCode = new GridColumn { Header = Lang.wRoomCfmCode, Binding = new Binding("wRoomCfmCode") };
            GridColumn _Dev_Col_wChipCode = new GridColumn { Header = Lang.global_txtChip, Binding = new Binding("wChipCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipCodeOptLst.Options } };
            GridColumn _Dev_Col_wYearMth = new GridColumn { Header = Lang.txtYearMth, Binding = new Binding("wYearMth") };
            GridColumn _Dev_Col_wSettleAmt_CurMthEnd_Inst = new GridColumn { Header = Lang.txtCurrentSettleAmt_MthEnd_Inst, Binding = new Binding("wSettleAmt_CurMthEnd_Inst") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };
            GridColumn _Dev_Col_wExpirePeriod = new GridColumn { Header = Lang.wExpirePeriod, Binding = new Binding("wExpirePeriod") };
            GridColumn _Dev_Col_wRemark_Instant = new GridColumn { Header = Lang.txtMthEndInstantDtl, Binding = new Binding("wRemark_Instant") };
            GridColumn _Dev_Col_txtAmount = new GridColumn { Header = Lang.wAmount, Binding = new Binding("wAmount") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };
            GridColumn _Dev_Col_txtOutstandAmt = new GridColumn { Header = Lang.txtOutstandAmt, Binding = new Binding("wOutstandAmt") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };
            GridColumn _Dev_Col_wRollTypeCodeCName = new GridColumn { Header = Lang.txtRollTypeCode, Binding = new Binding("wRollTypeCodeCName") };

            //DateTime
            GridColumn _Dev_Col_wCheckOutDateTime = new GridColumn { Header = Lang.txtIOUTime, Binding = new Binding("wCheckOutDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridColumn _Dev_Col_wUpdDt = new GridColumn { Header = Lang.wUpdDt, Binding = new Binding("wUpdDt") { StringFormat = ConstantString.STR_DATETIME } };
            GridColumn _Dev_Col_wInterestDate = new GridColumn { Header = Lang.wInterestDateTime, Binding = new Binding("wInterestDate") { StringFormat = ConstantString.STR_DATE } };
            GridColumn _Dev_Col_SettlementDate = new GridColumn { Header = Lang.txtSettlementDate, Binding = new Binding("wCheckOutDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridColumn _Dev_Col_wDate = new GridColumn { Header = Lang.global_txtInputDate, Binding = new Binding("wDate") { StringFormat = ConstantString.STR_DATE } };
            GridColumn _Dev_Col_wCurDateTime = new GridColumn { Header = Lang.wCurDateTime, Binding = new Binding("wCurDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridColumn _Dev_Col_wRoomBookDt = new GridColumn { Header = Lang.wRoomBookDt, Binding = new Binding("wRoomBookDt") { StringFormat = ConstantString.STR_DATE } };
            GridColumn _Dev_Col_wRoomCheckInDt = new GridColumn { Header = Lang.wRoomCheckInDt, Binding = new Binding("wRoomCheckInDt") { StringFormat = ConstantString.STR_DATE } };
            GridColumn _Dev_Col_wRoomDeptDt = new GridColumn { Header = Lang.wRoomDeptDt, Binding = new Binding("wRoomDeptDt ") { StringFormat = ConstantString.STR_DATETIME } };
            GridColumn _Dev_Col_wVoucherDt = new GridColumn { Header = Lang.wVoucherDt, Binding = new Binding("wVoucherDt ") { StringFormat = ConstantString.STR_DATE } };

            // Amount
            GridColumn _Dev_Col_wCapitalAmt = new GridColumn { Header = Lang.wCapitalAmt, Binding = new Binding("wCapitalAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCapitalAmtHKD = new GridColumn { Header = Lang.wCapitalAmtHKD, Binding = new Binding("wCapitalAmtHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wForeignCapitalAmt = new GridColumn { Header = Lang.wForeignCapitalAmt, Binding = new Binding("wForeignCapitalAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCreditAmt = new GridColumn { Header = Lang.wCreditAmt, Binding = new Binding("wCreditAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCreditAmtHKD = new GridColumn { Header = Lang.wCreditAmtHKD, Binding = new Binding("wCreditAmtHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wAmount = new GridColumn { Header = Lang.txtIOU10k, Binding = new Binding("wAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wPendingAmount = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstanding = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstanding_TextAmt = new GridColumn { Header = Lang.global_txtAmount10k, Binding = new Binding("wOutstanding") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRealDeduction = new GridColumn { Header = Lang.wDeduct_10K, Binding = new Binding("wRealDeduction") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRealOutStanding = new GridColumn { Header = Lang.wRealOutStanding_10K, Binding = new Binding("wRealOutStanding") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wMthInterestAmt = new GridColumn { Header = Lang.wMthInterestAmt, Binding = new Binding("wAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wFreezeAmt = new GridColumn { Header = Lang.wFreezeAmt, Binding = new Binding("wOutstanding") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wConfrimInterestAmount = new GridColumn { Header = Lang.txtInterest, Binding = new Binding("wConfrimInterestAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wConfrimPoint = new GridColumn { Header = Lang.wConfirmPoint, Binding = new Binding("wConfrimPoint") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRollingAmt = new GridColumn { Header = Lang.wRollingAmt, Binding = new Binding("wRollingAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCashChip = new GridColumn { Header = Lang.wCashChip_Tenk, Binding = new Binding("wCashChip") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wGrpTotAmt_Cash = new GridColumn { Header = Lang.wCashChip_ToNew_Tenk, Binding = new Binding("wGrpTotAmt_Cash") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wNNChip = new GridColumn { Header = Lang.wNNChip10k, Binding = new Binding("wNNChip") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wTotalAmount = new GridColumn { Header = Lang.wTotalAmount10k, Binding = new Binding("wTotalAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wAmount_CashChip = new GridColumn { Header = Lang.wCashChip_Tenk, Binding = new Binding("wAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wGrpTotAmt = new GridColumn { Header = Lang.wTotalAmount10k, Binding = new Binding("wGrpTotAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wAmount_Total = new GridColumn { Header = Lang.wSumAmount, Binding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wRoomExpAmt = new GridColumn { Header = Lang.wRoomExpAmt, Binding = new Binding("wRoomExpAmt") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wPrice = new GridColumn { Header = Lang.wPrice, Binding = new Binding("wPrice") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wCashRollS = new GridColumn { Header = Lang.wCashRollS_10k, Binding = new Binding("wCashRollS") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCashRollC = new GridColumn { Header = Lang.wCashRollC_10k, Binding = new Binding("wCashRollC") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wIOURoll = new GridColumn { Header = Lang.wIOURoll_10k, Binding = new Binding("wIOURoll") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCIOURoll = new GridColumn { Header = Lang.wCIOURoll_10k, Binding = new Binding("wCIOURoll") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wTotRollAmt = new GridColumn { Header = Lang.wTotRollAmt_10k, Binding = new Binding("wTotRollAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wDailyBal = new GridColumn { Header = Lang.wDailyBal, Binding = new Binding("wDailyBal") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wMthBal = new GridColumn { Header = Lang.wMthBal, Binding = new Binding("wMthBal") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCageDailyBal = new GridColumn { Header = Lang.wCageDailyBal, Binding = new Binding("wCageDailyBal") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCageMthBal = new GridColumn { Header = Lang.wCageMthBal, Binding = new Binding("wCageMthBal") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wPendingAmount_wPendingAmount = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wPendingAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstandAmt = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstandAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstandAmtHKD = new GridColumn { Header = Lang.wOutstandAmountHKD, Binding = new Binding("wOutstandAmtHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            GridColumn _Dev_Col_wIOUFreezeAmt = new GridColumn { Header = Lang.wFreezeAmt, Binding = new Binding("wIOUFreezeAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wMthInterestAmt_V2 = new GridColumn { Header = Lang.wMthInterestAmt, Binding = new Binding("wMthInterestAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstanding_V2 = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding_Sum") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRealOutStanding_V2 = new GridColumn { Header = Lang.wRealOutStanding_10K, Binding = new Binding("wRealOutstanding_Sum") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            GridColumn _Dev_Col_wOutstanding_V2_OD = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding_OD_Sum") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRealOutStanding_V2_OD = new GridColumn { Header = Lang.wRealOutStanding_10K, Binding = new Binding("wRealOutstanding_OD_Sum") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            GridColumn _Dev_Col_wOutstanding_V2_NS = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding_NSettle") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstanding_V2_Store = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding_Store") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            //Type
            GridColumn _Dev_Col_wIOUType = new GridColumn { Header = Lang.global_txtTypeCode, Binding = new Binding("wIOUType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.IOUTypeLst.Options } };
            GridColumn _Dev_Col_wCurrCode = new GridColumn { Header = Lang.global_txtCurrCode, Binding = new Binding("wCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridColumn _Dev_Col_wCurCode = new GridColumn { Header = Lang.global_txtCurrCode, Binding = new Binding("wCurCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridColumn _Dev_Col_wTranType_Chip = new GridColumn { Header = Lang.wType, Binding = new Binding("wTranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipTranTypeLst.Options } };
            GridColumn _Dev_Col_wTranType_IOU = new GridColumn { Header = Lang.global_txtTypeCode, Binding = new Binding("wTranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.IOUTranTypeLst.Options_IOU } };
            GridColumn _Dev_Col_wMType = new GridColumn { Header = Lang.global_txtTypeCode, Binding = new Binding("wMType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.AgentSummaryMTypeLst.Options } };

            //集團
            GridColumn _Dev_Col_wBAmount = new GridColumn { Header = Lang.wBAmount_10k, Binding = new Binding("wBAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wBChip_Win = new GridColumn { Header = Lang.global_txtChipWin, Binding = new Binding("wBChip_Win") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wBChip_Store = new GridColumn { Header = Lang.typeChip_StoreC, Binding = new Binding("wBChip_Store") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wBAmountHKD = new GridColumn { Header = Lang.txtToHKD, Binding = new Binding("wBAmountHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wHoldChipAmt = new GridColumn { Header = Lang.global_txtHoldChipAmt10K, Binding = new Binding("wHoldChipAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wHoldChipAmtHKD = new GridColumn { Header = Lang.txtToHKD, Binding = new Binding("wHoldChipAmtHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            //還款方案
            GridColumn _Dev_Col_wIOUNonOutstandingExpire = new GridColumn { Header = Lang.wIOUNonOutstandingExpire, Binding = new Binding("wIOUNonOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wIOUOutstandingExpire = new GridColumn { Header = Lang.wIOUOutstandingExpire, Binding = new Binding("wIOUOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOperationNonOutstandingExpire = new GridColumn { Header = Lang.wOperationNonOutstandingExpire, Binding = new Binding("wOperationNonOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOperationOutstandingExpire = new GridColumn { Header = Lang.wOperationOutstandingExpire, Binding = new Binding("wOperationOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wForeignNonOutstandingExpire = new GridColumn { Header = Lang.wForeignNonOutstandingExpire, Binding = new Binding("wForeignNonOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wForeignOutstandingExpire = new GridColumn { Header = Lang.wForeignOutstandingExpire, Binding = new Binding("wForeignOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wLastContactDate = new GridColumn { Header = "", CellTemplate = Application.Current.FindResource("Template_PaymentSolution_Date") as DataTemplate };

            //PopCS_CA_Rolling
            GridColumn _Dev_Col_wRollAmt = new GridColumn { Header = Lang.wRollingAmt, Binding = new Binding("wRolling") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRollAmtHKD = new GridColumn { Header = Lang.txtToHKD, Binding = new Binding("wRollingHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            //PopCS_CA_ChipTranI
            GridColumn _Dev_Col_wIAmount = new GridColumn { Header = Lang.wCashChip_Tenk, Binding = new Binding("wIAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wIAmountHKD = new GridColumn { Header = Lang.txtToHKD, Binding = new Binding("wIAmountHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            //PopCS_CI_M_Amount
            GridColumn _Dev_Col_wMthInterest = new GridColumn { Header = Lang.wMthInterestAmt, Binding = new Binding("wMthInterestAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wMthInterestAmtHKD = new GridColumn { Header = Lang.txtToHKD, Binding = new Binding("wMthInterestAmtHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            //PopupGetAgentComm, PopupGetAgentSharePoint, PopupGetAgentNonSharePoint
            GridColumn _Dev_Col_wCommRate = new GridColumn { Header = Lang.wCommRate, Binding = new Binding("wCommRate") };
            GridColumn _Dev_Col_wDrinkRate = new GridColumn { Header = Lang.wDrinkRate, Binding = new Binding("wDrinkRate") };
            GridColumn _Dev_Col_wRollingOrg = new GridColumn { Header = Lang.wRolling, Binding = new Binding("wRollingOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wCommOrg = new GridColumn { Header = Lang.wComm, Binding = new Binding("wCommOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wDrinkShareOrg = new GridColumn { Header = Lang.wDrinkShare, Binding = new Binding("wDrinkShareOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wDrinkNonShareOrg = new GridColumn { Header = Lang.wDrinkNonShare, Binding = new Binding("wDrinkNonShareOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wDrinkGrpStr = new GridColumn { Header = Lang.wDrinkGrp, Binding = new Binding("wDrinkGrpStr") };
            GridColumn _Dev_Col_wIsLocalCapitalStr = new GridColumn { Header = Lang.wIsLocalCapital, Binding = new Binding("wIsLocalCapitalStr") };

            #endregion Define Dev GridColumn

            #region Dev Grid Template

            switch (_pPage) {
                //已簽額
                case "Dev_PopCS_wRealOutstanding_Sum":
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_wCapitalAmt);
                    _DevGridCol.Add(_Dev_Col_wMthInterestAmt_V2);
                    _DevGridCol.Add(_Dev_Col_wIOUFreezeAmt);

                    _DevGridCol.Add(_Dev_Col_wOutstanding_V2);
                    _DevGridCol.Add(_Dev_Col_wRealOutStanding_V2);
                    break;

                //過期
                case "Dev_PopCS_wRealOutstanding_OD_Sum":
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_wCapitalAmt);
                    _DevGridCol.Add(_Dev_Col_wMthInterestAmt_V2);
                    _DevGridCol.Add(_Dev_Col_wIOUFreezeAmt);

                    _DevGridCol.Add(_Dev_Col_wOutstanding_V2_OD);
                    _DevGridCol.Add(_Dev_Col_wRealOutStanding_V2_OD);
                    break;

                //未結算
                case "Dev_PopCS_wOutstanding_NSettle":
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_wCapitalAmt);
                    _DevGridCol.Add(_Dev_Col_wMthInterestAmt_V2);
                    _DevGridCol.Add(_Dev_Col_wIOUFreezeAmt);
                    _DevGridCol.Add(_Dev_Col_wOutstanding_V2_NS);
                    break;

                //暫存未取
                case "Dev_PopCS_wOutstanding_Store":
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_wCapitalAmt);
                    _DevGridCol.Add(_Dev_Col_wMthInterestAmt_V2);
                    _DevGridCol.Add(_Dev_Col_wIOUFreezeAmt);

                    _DevGridCol.Add(_Dev_Col_wOutstanding_V2_Store);
                    break;

                case "Dev_PopCS_CI_FREEZE_Amount":
                case "Dev_PopCS_CI_FREEZE_Amount_p":
                    _GridView.Columns.Add(_Col_iouAgentCode);
                    _GridView.Columns.Add(_Col_iouAgentName);
                    _GridView.Columns.Add(_Col_wFreezeAgentCode);
                    _GridView.Columns.Add(_Col_wFreezeAgentCName);
                    _GridView.Columns.Add(_Col_wOrgCurrCode);
                    _GridView.Columns.Add(_Col_wFreezeAmtOrg);
                    _GridView.Columns.Add(_Col_wToCurrCode);
                    _GridView.Columns.Add(_Col_wFreezeRatedAmt);
                    _GridView.Columns.Add(_Col_wRefNo);
                    break;
                case "Dev_PopCS_CI_EXPCREDITAMT_Amount_p":
                    _GridView.Columns.Add(_Col_wInterestDate);
                    _GridView.Columns.Add(_Col_wConfrimInterestAmount);
                    _GridView.Columns.Add(_Col_wConfrimPoint);
                    break;
                case "Dev_PopCS_CI_SO_IOUNotExpired":
                case "Dev_PopCS_CI_SO_IOUNotExpired_p":
                case "Dev_PopCS_CI_CREDITAMTU_IOUNotExpired":
                case "Dev_PopCS_CI_CREDITAMTU_IOUNotExpired_p":
                case "Dev_PopCS_CI_POKER_IOUNotExpired":
                case "Dev_PopCS_CI_POKER_IOUNotExpired_p":
                case "Dev_PopCS_CI_CASHTYPECH_IOUNotExpired":
                case "Dev_PopCS_CI_SO_IOUExpired":
                case "Dev_PopCS_CI_SO_IOUExpired_p":
                case "Dev_PopCS_CI_CREDITAMTU_IOUExpired":
                case "Dev_PopCS_CI_CREDITAMTU_IOUExpired_p":
                case "Dev_PopCS_CI_POKER_IOUExpired":
                case "Dev_PopCS_CI_POKER_IOUExpired_p":
                case "Dev_PopCS_CI_CASHTYPECH_IOUExpired":
                case "Dev_PopCS_CI_SO_IOU":
                case "Dev_PopCS_CI_SO_IOU_p":
                case "Dev_PopCS_CI_CREDITAMTU_IOU":
                case "Dev_PopCS_CI_CREDITAMTU_IOU_p":
                case "Dev_PopCS_CI_POKER_IOU":
                case "Dev_PopCS_CI_POKER_IOU_p":
                case "Dev_PopCS_CI_CASHTYPECH_IOU":
                    _DevGridCol.Add(_Dev_Col_wCageCName);
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_wCheckOutDateTime);
                    _DevGridCol.Add(_Dev_Col_wBorrower);
                    _DevGridCol.Add(_Dev_Col_wRealCustName);
                    _DevGridCol.Add(_Dev_Col_wRefNo);
                    _DevGridCol.Add(_Dev_Col_wAmount);
                    _DevGridCol.Add(_Dev_Col_wOutstanding);
                    //_DevGridCol.Add(_Dev_Col_wHoldIOUAmount);
                    //_DevGridCol.Add(_Dev_Col_wHoldIOUOutstanding);
                    _DevGridCol.Add(_Dev_Col_wRemark);
                    _DevGridCol.Add(_Dev_Col_wCreditDay);
                    _DevGridCol.Add(_Dev_Col_wDaysPassed);
                    _DevGridCol.Add(_Dev_Col_wDaysLeft);
                    _DevGridCol.Add(_Dev_Col_wUpdBy);

                    //--------------------------------------------

                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wCheckOutDateTime);
                    _GridView.Columns.Add(_Col_wBorrower);
                    _GridView.Columns.Add(_Col_wRealCustName);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wAmountOrg);
                    _GridView.Columns.Add(_Col_wOutstandingOrg);
                    _GridView.Columns.Add(_Col_wAmount);
                    _GridView.Columns.Add(_Col_wPendingAmount);
                    _GridView.Columns.Add(_Col_wHoldIOUAmount);
                    _GridView.Columns.Add(_Col_wHoldIOUOutstanding);
                    _GridView.Columns.Add(_Col_wHoldIOUAmountDiff);
                    _GridView.Columns.Add(_Col_wHoldIOUOutstandingDiff);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wCreditDay);
                    _GridView.Columns.Add(_Col_wDaysPassed);
                    _GridView.Columns.Add(_Col_wDaysLeft);
                    _GridView.Columns.Add(_Col_wUpdBy);
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired":
                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_p":
                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_Loan":
                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_Loan_p":
                case "Dev_PopCS_CI_OPERATE_IOUNotExpired":
                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_p":
                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_Loan":
                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_Loan_p":
                case "Dev_PopCS_CI_FOREIGN_IOUExpired":
                case "Dev_PopCS_CI_FOREIGN_IOUExpired_p":
                case "Dev_PopCS_CI_FOREIGN_IOUExpired_Loan":
                case "Dev_PopCS_CI_FOREIGN_IOUExpired_Loan_p":
                case "Dev_PopCS_CI_OPERATE_IOUExpired":
                case "Dev_PopCS_CI_OPERATE_IOUExpired_p":
                case "Dev_PopCS_CI_OPERATE_IOUExpired_Loan":
                case "Dev_PopCS_CI_OPERATE_IOUExpired_Loan_p":
                case "Dev_PopCS_CI_FOREIGN_IOU":
                case "Dev_PopCS_CI_FOREIGN_IOU_p":
                case "Dev_PopCS_CI_FOREIGN_IOU_Loan":
                case "Dev_PopCS_CI_FOREIGN_IOU_Loan_p":
                case "Dev_PopCS_CI_FOREIGN_IOU_Store":
                case "Dev_PopCS_CI_FOREIGN_IOU_Store_p":
                case "Dev_PopCS_CI_FOREIGN_IOU_NSettle":
                case "Dev_PopCS_CI_FOREIGN_IOU_NSettle_p":
                case "Dev_PopCS_CI_OPERATE_IOU":
                case "Dev_PopCS_CI_OPERATE_IOU_p":
                case "Dev_PopCS_CI_OPERATE_IOU_Loan":
                case "Dev_PopCS_CI_OPERATE_IOU_Loan_p":
                case "Dev_PopCS_CI_OPERATE_IOU_Store":
                case "Dev_PopCS_CI_OPERATE_IOU_Store_p":
                case "Dev_PopCS_CI_OPERATE_IOU_NSettle":
                case "Dev_PopCS_CI_OPERATE_IOU_NSettle_p":
                    _DevGridCol.Add(_Dev_Col_wCageCName);
                    _DevGridCol.Add(_Dev_Col_wSite);
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_SettlementDate);
                    _DevGridCol.Add(_Dev_Col_wBorrower);
                    _DevGridCol.Add(_Dev_Col_wRefNo);
                    _DevGridCol.Add(_Dev_Col_wAmount);
                    _DevGridCol.Add(_Dev_Col_wOutstanding);
                    _DevGridCol.Add(_Dev_Col_wRemark);
                    _DevGridCol.Add(_Dev_Col_wCreditDay);
                    _DevGridCol.Add(_Dev_Col_wDaysPassed);
                    _DevGridCol.Add(_Dev_Col_wDaysLeft);
                    _DevGridCol.Add(_Dev_Col_wIOUType);
                    _DevGridCol.Add(_Dev_Col_wUpdBy);

                    //------------------------------------------------

                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wSite);
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_SettlementDate);
                    _GridView.Columns.Add(_Col_wBorrower);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wAmountOrg);
                    _GridView.Columns.Add(_Col_wOutstandingOrg);
                    _GridView.Columns.Add(_Col_wAmount);
                    _GridView.Columns.Add(_Col_wPendingAmount);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wCreditDay);
                    _GridView.Columns.Add(_Col_wDaysPassed);
                    _GridView.Columns.Add(_Col_wDaysLeft);
                    _GridView.Columns.Add(_Col_wIOUType);
                    _GridView.Columns.Add(_Col_wUpdBy);
                    break;
            }
            #endregion Dev Grid Template

            #region Dev Call Popup

            switch (_pPage) {
                case "Dev_PopCS_RemarkForAgent":

                    //if (curCreditControlV2_AgentCodeIn == _pValue && _pValue != AgentSummaryData.wAgentCodeIn) {
                    if (_pValue != AgentSummaryData.wAgentCodeIn) {
                        //if this agent tab is not collapsed
                        CreatePopup_AgentSummary(_pValue);
                        //break;
                    } else {

                        PopUpAgentRemark(_pValue);
                        curCreditControlV2_AgentCodeIn = _pValue;


                    }
                    break;
                case "Dev_PopCS_RemarkForAgentUpLevel":
                    PopUpAgentRemark(_pValue);
                    break;
                //已簽額
                case "Dev_PopCS_wRealOutstanding_Sum":
                    CreatePopup_DevTreeList(new PopupDevGridModel() {
                        pCol = _DevGridCol,
                        pDataSet = new List<object>(GetAgentSummaryCredit_Dtl_V3(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Rt() {
                            pCurrCode = __SelectedCurrency,
                            pAgentCodeIn = _pValue,
                            pCreditType = CreditStatusItemV3.First()
                        }).wLst.Where(q => q.wOutstanding_Sum > 0)),
                        pTitle = Lang.txtDetailInfo,
                        pKeyFieldName = "wAgentCodeIn",
                        pParentFieldName = "wUpLvlAgentCodeIn"
                    });
                    break;
                //過期
                case "Dev_PopCS_wRealOutstanding_OD_Sum":
                    CreatePopup_DevTreeList(new PopupDevGridModel() {
                        pCol = _DevGridCol,
                        pDataSet = new List<object>(GetAgentSummaryCredit_Dtl_V3(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Rt() {
                            pCurrCode = __SelectedCurrency,
                            pAgentCodeIn = _pValue,
                            pCreditType = CreditStatusItemV3.First()
                        }).wLst.Where(q => q.wOutstanding_OD_Sum > 0)),
                        pTitle = Lang.txtDetailInfo,
                        pKeyFieldName = "wAgentCodeIn",
                        pParentFieldName = "wUpLvlAgentCodeIn"
                    });
                    break;
                //未結算
                case "Dev_PopCS_wOutstanding_NSettle":
                    CreatePopup_DevTreeList(new PopupDevGridModel() {
                        pCol = _DevGridCol,
                        pDataSet = new List<object>(GetAgentSummaryCredit_Dtl_V3(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Rt() {
                            pCurrCode = __SelectedCurrency,
                            pAgentCodeIn = _pValue,
                            pCreditType = CreditStatusItemV3.First()
                        }).wLst.Where(q => q.wOutstanding_NSettle > 0)),
                        pTitle = Lang.txtDetailInfo,
                        pKeyFieldName = "wAgentCodeIn",
                        pParentFieldName = "wUpLvlAgentCodeIn"
                    });
                    break;
                //暫存未取
                case "Dev_PopCS_wOutstanding_Store":
                    CreatePopup_DevTreeList(new PopupDevGridModel() {
                        pCol = _DevGridCol,
                        pDataSet = new List<object>(GetAgentSummaryCredit_Dtl_V3(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Rt() {
                            pCurrCode = __SelectedCurrency,
                            pAgentCodeIn = _pValue,
                            pCreditType = CreditStatusItemV3.First()
                        }).wLst.Where(q => q.wOutstanding_Store > 0)),
                        pTitle = Lang.txtDetailInfo,
                        pKeyFieldName = "wAgentCodeIn",
                        pParentFieldName = "wUpLvlAgentCodeIn"
                    });
                    break;

                case "Dev_PopCS_CI_FREEZE_Amount":
                    #region PopCS_CI_FREEZE_Amount

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(GetAgentSummaryCredit_FreezeDtl(new Base.BaseService.GetAgentSummaryCredit_FreezeDtlRt() { pAgentCodeIn = _pValue, pIsUpAgent = 'Y', pCurrCode = SelectedCurrency }).wLst),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FREEZE_Amount

                    break;

                case "Dev_PopCS_CI_FREEZE_Amount_p":

                    #region PopCS_CI_FREEZE_Amount_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(GetAgentSummaryCredit_FreezeDtl(new Base.BaseService.GetAgentSummaryCredit_FreezeDtlRt() { pAgentCodeIn = _pValue, pIsUpAgent = 'N' }).wLst),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_FREEZE_Amount_p

                    break;

                case "Dev_PopCS_CI_EXPCREDITAMT_Amount_p":

                    #region PopCS_CI_EXPCREDITAMT_Amount_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(__repository.GetMonthlyInterest(new GetMonthlyInterestRt() { pAgentCodeIn = _pValue, pStatus = "A" }).wLst.OrderBy(o => o.wAgentCode_Display).ThenByDescending(o => o.wCurDateTime)),
                        pTitle = Lang.txtDetailInfo
                    });

                    #endregion PopCS_CI_EXPCREDITAMT_Amount_p

                    break;

                case "Dev_PopCS_CI_SO_IOUNotExpired":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "SO", "N").wLst);

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "SO", "N").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_SO_IOUNotExpired_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "SO", "N").wLst);

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "SO", "N").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUNotExpired":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "IOU", "N").wLst);

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "IOU", "N").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUNotExpired_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "IOU", "N").wLst);

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "IOU", "N").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_POKER_IOUNotExpired":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "PO", "N").wLst);

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    break;

                case "Dev_PopCS_CI_POKER_IOUNotExpired_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "PO", "N").wLst);

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    break;

                case "Dev_PopCS_CI_CASHTYPECH_IOUNotExpired":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "CH", "N").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "CH", "N").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_SO_IOUExpired":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "SO", "OD").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "SO", "OD").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_SO_IOUExpired_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "SO", "OD").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "SO", "OD").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUExpired":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "IOU", "OD").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "IOU", "OD").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUExpired_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "IOU", "OD").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "IOU", "OD").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_POKER_IOUExpired":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "PO", "OD").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    break;

                case "Dev_PopCS_CI_POKER_IOUExpired_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "PO", "OD").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    break;

                case "Dev_PopCS_CI_CASHTYPECH_IOUExpired":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "CH", "OD").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "CH", "OD").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_SO_IOU":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "SO", "ALL").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "SO", "ALL").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_SO_IOU_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "SO", "ALL").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "SO", "ALL").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOU":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "IOU", "ALL").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "IOU", "ALL").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOU_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "IOU", "ALL").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "IOU", "ALL").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_POKER_IOU":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "PO", "ALL").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    break;

                case "Dev_PopCS_CI_POKER_IOU_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "PO", "ALL").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    break;

                case "Dev_PopCS_CI_CASHTYPECH_IOU":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "CH", "ALL").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "CH", "ALL").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "F", "N").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "F", "N").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "F", "N").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "F", "N").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_Loan":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "F", "N_L").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_Loan_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "F", "N_L").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "Y", "N").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "Y", "N").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "Y", "N").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "Y", "N").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_Loan":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "Y", "N_L").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_Loan_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "Y", "N_L").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUExpired":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "F", "OD").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "F", "OD").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUExpired_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "F", "OD").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "F", "OD").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;
                case "Dev_PopCS_CI_FOREIGN_IOUExpired_Loan":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "F", "OD_L").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUExpired_Loan_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "F", "OD_L").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;

                case "Dev_PopCS_CI_OPERATE_IOUExpired":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "Y", "OD").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "Y", "OD").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_OPERATE_IOUExpired_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "Y", "OD").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "Y", "OD").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;
                case "Dev_PopCS_CI_OPERATE_IOUExpired_Loan":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "Y", "OD_L").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;

                case "Dev_PopCS_CI_OPERATE_IOUExpired_Loan_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "Y", "OD_L").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOU":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "F", "ALL").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "F", "ALL").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOU_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "F", "ALL").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "F", "ALL").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Loan":      // Loan
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "F", "L").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Loan_p":      // Loan
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "F", "L").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Store":      // Loan
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "F", "STORE").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Store_p":      // Loan
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "F", "STORE").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_NSettle":      // Loan
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "F", "NS").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_NSettle_p":      // Loan
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "F", "NS").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;

                case "Dev_PopCS_CI_OPERATE_IOU":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "Y", "ALL").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "Y", "ALL").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;

                case "Dev_PopCS_CI_OPERATE_IOU_p":
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "Y", "ALL").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });

                    //CreatePopup_DevGrid(new PopupDevGridModel() {
                    //    pCol = _DevGridCol,
                    //    pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "Y", "ALL").wLst),
                    //    pTitle = Lang.txtDetailInfo
                    //});

                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Loan":      // Loan
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "Y", "L").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Loan_p":      // Loan
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "Y", "L").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Store":      // Loan
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "Y", "STORE").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Store_p":      // Loan
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "Y", "STORE").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_NSettle":      // Loan
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'Y', "Y", "NS").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_NSettle_p":      // Loan
                    data = new List<Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Result>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(_pValue, 'N', "Y", "NS").wLst);
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = data.Cast<object>().ToList(),
                        pTitle = GetCurrencySummary(data)
                    });
                    break;
            }

            #endregion Dev Call Popup
        }

        private async void Pop_Page_BPlay(object pRecord) {
            try {
                IsBusy = true;
                GetCustWinLossTranListResult rst = (GetCustWinLossTranListResult)pRecord;

                if (!string.IsNullOrEmpty(rst.wRefNoBPlay)) {
                    Base.BaseService.GetBPlayTranDtl_BaseRp _u = await GetBPlayTranDtl_Base(rst.wRefNoBPlay);

                    if (_u.wRecordCount > 0) {
                        Base.BaseService.GetBPlayTranDtl_BaseResult _bRst = new Base.BaseService.GetBPlayTranDtl_BaseResult();
                        _bRst = _u.wLst.FirstOrDefault();
                        CreateFlowPopup("RollsMary.BPlay.dll", "RollsMary.BPlay.View.BPlayDtlView", ViewModelCode.BPLAY_DTL,
                            new FlowModel() { bFlowCd = "BPlay", pBPlayRefNo = _bRst.wRefNo, pCapitalType = _bRst.wCapitalType, pCapLimit = _bRst.wCapLimit ?? 'N', pBPlayRollSource = _bRst.wRollSource, bActionType = ActionType.EDIT, pRateType = _bRst.wRateType },
                            new BPlayModel() { bRowID = _bRst.RowID, bRefNo = _bRst.wRefNo, pBPlayTranRID = _bRst.wBPlayTranRID }, ActionType.EDIT);
                    }


                }
            } catch (Exception) {

            } finally {

                IsBusy = false;
            }

        }

        private async void Pop_Page_APlay(object pRecord) {
            try {
                IsBusy = true;
                GetCustWinLossTranListResult rst = (GetCustWinLossTranListResult)pRecord;
                CreatePage("RollsMary.Rolling.dll", "RollsMary.Rolling.View.RollingCenterDtlView"
                    , ViewModelCode.ROLLCENTERDTL
                    , new ModelBase() { bActionType = ActionType.EDIT, bAgentCodeIn = rst.wAgentCodeIn, bGuid = rst.wBatchGuid, bRefNo = rst.wRefNoATA }, ActionType.EDIT);
            } catch (Exception) {

            } finally {

                IsBusy = false;
            }

        }


        /// <summary>
        /// 2019-05-29 OP#28413,獲取月結按XXX，label
        /// </summary>
        /// <param name="pValues"></param>
        private async void OnSearchLabelCommand(string[] pValues) {
            var _rp = await __repository.GetAgentAccountTypeLabel(new GetAgentAccountTypeLabelRt() { pAgentCodeIn = pValues[0], pYearMth = pValues[1] });
            if (_rp.msg == "OK") {
                IsShowAccLabelN = _rp.wLst.Any(w => w.wLabelCode == "MONTH_ACCOUNT_TYPE1");
                IsShowAccLabelG = _rp.wLst.Any(w => w.wLabelCode == "MONTH_ACCOUNT_TYPE2");
                IsShowAccLabelA = _rp.wLst.Any(w => w.wLabelCode == "MONTH_ACCOUNT_TYPE3");
                IsShowAccLabelS = _rp.wLst.Any(w => w.wLabelCode == "MONTH_ACCOUNT_TYPE4");
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

        }

        private Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rp Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(string pAgentCodeIn, char pIsUpAgent, string pType, string pMode) {
            return GetAgentSummaryCredit_UpLvl_Dtl_V2(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() {
                pAgentCodeIn = pAgentCodeIn,
                pIsUpAgent = pIsUpAgent,
                pType = pType,
                pMode = pMode
            });
        }

        private Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Rp Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(string pAgentCodeIn, char pIsUpAgent, string pType, string pMode) {
            return GetAgentSummaryCredit_UpLvl_Dtl_V3(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Rt() {
                pAgentCodeIn = pAgentCodeIn,
                pIsUpAgent = pIsUpAgent,
                pType = pType,
                pMode = pMode,
                pCurrCode = SelectedCurrency
            });
        }


        private async void Load_CustomerChipTranInfo() {
            //string _year = PeriodDateTime.ToString("yyyy");
            //string _month = PeriodDateTime.ToString("MM");
            try {
                IsCustChipInfoBusy = true;
                GetCustomerChipTranInfoRp _rp = await __repository.GetCustomerChipTranInfo(new GetCustomerChipTranInfoRt() {
                    pAgentCodeIn = AgentSummaryData.wAgentCodeIn
                });

                CustomerChipTranInfo = new ObservableCollection<GetCustomerChipTranInfoResult>(_rp.wLst);
            } finally {
                IsCustChipInfoBusy = false;
            }
        }

        private void Cal_CreditSummary(string pAgentCodeIn, List<GetAgentSummaryCredit_UpLvlResult> pCredit, List<GetAgentSummaryCredit_UpLvl_DtlResult> pCreditDtl, List<GetAgentSummaryCredit_UpLvl_AgentLevelResult> pCreditAgentLv, bool UpLv) {
            //AgentSummaryCredit_UpLvl_Dtl_Filter
            List<GetAgentSummaryCredit_UpLvl_DtlResult> _AgentSummaryCredit_UpLvl_Dtl_Filter = new List<GetAgentSummaryCredit_UpLvl_DtlResult>();
            if (pCreditDtl != null) {
                _AgentSummaryCredit_UpLvl_Dtl_Filter.AddRange(pCreditDtl.Where(q => q.wIsNormalM == "N" && q.wIOUType == "FM").ToList());
                _AgentSummaryCredit_UpLvl_Dtl_Filter.AddRange(pCreditDtl.Where(q => q.wIsNormalM == "Y" && q.wIOUType == "IOU").ToList());
            }

            if (!UpLv && pCreditDtl != null) {
                if (CreditStatusItem == "ALL" || CreditStatusItem == "F") {
                    _AgentSummaryCredit_UpLvl_Dtl_Filter.AddRange(pCreditDtl.Where(q => q.wIsNormalM == "N" && q.wIOUType == "FIOU").ToList());
                }
                if (CreditStatusItem == "ALL" || CreditStatusItem == "Y") {
                    _AgentSummaryCredit_UpLvl_Dtl_Filter.AddRange(pCreditDtl.Where(q => q.wIsNormalM == "N" && q.wIOUType == "YIOU").ToList());
                }
            }

            Cal_CreditSummary(pAgentCodeIn, pCredit, _AgentSummaryCredit_UpLvl_Dtl_Filter, UpLv);

            if (pCredit.Count() > 0) {
                int _AgentLvl = Cal_CreditSummary(pAgentCodeIn, pCredit, pCreditAgentLv, _AgentSummaryCredit_UpLvl_Dtl_Filter);

                if (UpLv) {
                    PopCredit_Summary_UpLv = new ObservableCollection<GetAgentSummaryCredit_UpLvlResult>(pCredit);
                    PopCredit_Summary_UpLv_Dtl = new ObservableCollection<GetAgentSummaryCredit_UpLvl_DtlResult>(_AgentSummaryCredit_UpLvl_Dtl_Filter);
                    PopCredit_Summary_UpLv_AgLv = new ObservableCollection<GetAgentSummaryCredit_UpLvl_AgentLevelResult>(pCreditAgentLv);

                    AgentSummaryCredit_Summary_UpLv = new ObservableCollection<GetAgentSummaryCredit_UpLvlResult>(pCredit.Where(q => (q.wAgentLevel < _AgentLvl || q.wAgentCodeIn == pAgentCodeIn) && pCreditAgentLv.Where(m => m.wAgentCodeIn == pAgentCodeIn).Select(p => p.wLvlAgentCodeIn).Contains(q.wAgentCodeIn)).OrderBy(q => q.wAgentLevel));
                } else {
                    PopCredit_Summary = new ObservableCollection<GetAgentSummaryCredit_UpLvlResult>(pCredit);
                    PopCredit_Summary_Dtl = (pCreditDtl == null) ? new ObservableCollection<GetAgentSummaryCredit_UpLvl_DtlResult>() : new ObservableCollection<GetAgentSummaryCredit_UpLvl_DtlResult>(pCreditDtl);
                    PopCredit_Summary_AgLv = new ObservableCollection<GetAgentSummaryCredit_UpLvl_AgentLevelResult>(pCreditAgentLv);

                    AgentSummaryCredit_UpLvl_Dtl_Filter = _AgentSummaryCredit_UpLvl_Dtl_Filter;
                    AgentSummaryCredit_Summary = new ObservableCollection<GetAgentSummaryCredit_UpLvlResult>(pCredit.Where(q => (q.wAgentLevel < _AgentLvl || q.wAgentCodeIn == pAgentCodeIn) && pCreditAgentLv.Where(m => m.wAgentCodeIn == pAgentCodeIn).Select(p => p.wLvlAgentCodeIn).Contains(q.wAgentCodeIn)).OrderBy(q => q.wAgentLevel));
                }

                CreditControlSummaryCredit_Summary = new ObservableCollection<GetAgentSummaryCredit_UpLvlResult>(pCredit.Where(q => (q.wAgentLevel < _AgentLvl || q.wAgentCodeIn == pAgentCodeIn) && pCreditAgentLv.Where(m => m.wAgentCodeIn == pAgentCodeIn).Select(p => p.wLvlAgentCodeIn).Contains(q.wAgentCodeIn)).OrderBy(q => q.wAgentLevel));
            }
        }

        private void Cal_CreditSummary(string pAgentCodeIn, List<GetAgentSummaryCredit_UpLvlResult> pCredit, List<GetAgentSummaryCredit_UpLvl_DtlResult> pCreditDtl_Filter, bool UpLv) {
            //Update wRealInterest to 0
            foreach (var _CreditHeader in pCredit) {
                if (UpLv) {
                    _CreditHeader.wRealMonthlyInterest = _CreditHeader.wMthInterestAmt ?? 0;
                    _CreditHeader.wRealDLCapital = _CreditHeader.wCapitalAmt ?? 0;
                    _CreditHeader.wTtlCreditAmt = (decimal)(_CreditHeader.wCapitalAmt + _CreditHeader.wMasterCasinoCreditAmt +
                                                                _CreditHeader.wCreditCapitalAmt + _CreditHeader.wMthInterestAmt + _CreditHeader.wNonGroupCreditAmt);
                } else {
                    if (_CreditHeader.wAgentCodeIn == pAgentCodeIn) {
                        _CreditHeader.wRealDLCapital = 0;
                        _CreditHeader.wRealMonthlyInterest = 0;
                    } else {
                        _CreditHeader.wRealDLCapital = _CreditHeader.wCapitalAmt ?? 0;
                        _CreditHeader.wRealMonthlyInterest = _CreditHeader.wMthInterestAmt ?? 0;
                    }

                    _CreditHeader.wTtlCreditAmt = (decimal)(_CreditHeader.wCapitalAmt + _CreditHeader.wMasterCasinoCreditAmt + _CreditHeader.wCreditCapitalAmt + _CreditHeader.wMthInterestAmt + _CreditHeader.wNonGroupCreditAmt);

                    _CreditHeader.wRealExpireDLCapital = 0;
                }
            }

            //Update wRealOutStanding  = wOutStanding and wRealDeduction = 0
            foreach (var _CreditDetail in pCreditDtl_Filter) {
                _CreditDetail.wRealOutStanding = _CreditDetail.wOutstanding ?? 0;
                if (_CreditDetail.wTranType == "TSO" || _CreditDetail.wTranType == "CWO") {
                    _CreditDetail.wRealOutStanding = _CreditDetail.wRealOutStanding * -1;
                }
                _CreditDetail.wRealDeduction = 0;
            }

            //用凍M減M
            List<GetAgentSummaryCredit_UpLvl_DtlResult> _loopFreeze = (from a1 in pCreditDtl_Filter
                                                                       where a1.wRealOutStanding != 0 && a1.wIsFreeze == "Y"
                                                                       select a1).OrderBy(q => q.wCurDateTime).ToList();
            foreach (var _CreditDetailFreeze in _loopFreeze) {
                List<GetAgentSummaryCredit_UpLvl_DtlResult> _loopFreezeDtl = (from a1 in pCreditDtl_Filter
                                                                              where a1.wRealOutStanding != 0 && a1.wIsFreeze == "N" && a1.wRefNo == _CreditDetailFreeze.wRefNo
                                                                              select a1).ToList();
                foreach (var _CreditDetailFreezeM in _loopFreezeDtl) {
                    if (_CreditDetailFreeze.wRealOutStanding != 0 && _CreditDetailFreezeM.wRealOutStanding != 0) {
                        _CreditDetailFreezeM.wRealDeduction = _CreditDetailFreezeM.wRealDeduction + _CreditDetailFreeze.wRealOutStanding;
                        _CreditDetailFreezeM.wRealOutStanding = _CreditDetailFreezeM.wRealOutStanding - _CreditDetailFreeze.wRealOutStanding;
                        _CreditDetailFreeze.wRealDeduction = _CreditDetailFreeze.wRealOutStanding;
                        _CreditDetailFreeze.wRealOutStanding = 0;
                    }
                }
            }
        }

        private int Cal_CreditSummary(string pAgentCodeIn, List<GetAgentSummaryCredit_UpLvlResult> pCredit, List<GetAgentSummaryCredit_UpLvl_AgentLevelResult> pCreditAgentLv, List<GetAgentSummaryCredit_UpLvl_DtlResult> pCreditDtl_Filter) {
            int _AgentLvl;
            _AgentLvl = (int)pCredit.Where(q => q.wAgentCodeIn == pAgentCodeIn).FirstOrDefault().wAgentLevel;
            List<GetAgentSummaryCredit_UpLvlResult> _loopHeader = pCredit.OrderByDescending(q => q.wAgentLevel).ToList();
            foreach (var _CreditHeader in _loopHeader) {
                List<GetAgentSummaryCredit_UpLvl_AgentLevelResult> _tmpAgentLevel = (pCreditAgentLv == null) ? new List<GetAgentSummaryCredit_UpLvl_AgentLevelResult>() : pCreditAgentLv.Where(q => q.wLvlAgentCodeIn == _CreditHeader.wAgentCodeIn).ToList();

                //Display To DataGrid
                if (pCredit.Where(q => ((q.wAgentLevel < _AgentLvl || q.wAgentCodeIn == pAgentCodeIn) && q.wAgentCodeIn == _CreditHeader.wAgentCodeIn)).Count() > 0) {
                    GetAgentSummaryCredit_UpLvlResult _data = pCredit.Where(q => q.wAgentCodeIn == _CreditHeader.wAgentCodeIn).FirstOrDefault();
                    _data.wTtlOutstanding = (from a1 in pCreditDtl_Filter
                                             join a2 in _tmpAgentLevel on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                             where a1.wRealOutStanding != 0 && a1.wIsFreeze == "N" && (a1.wTranType != "TSO" && a1.wTranType != "CWO")
                                             select a1.wRealOutStanding).Sum();
                    _data.wTtlOverOutstanding = (decimal)_data.wTtlCreditAmt - _data.wTtlOutstanding;

                    _data.wTtlExpireOutstanding = (from a1 in pCreditDtl_Filter
                                                   join a2 in _tmpAgentLevel on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                                   where a1.wRealOutStanding != 0 && a1.wIsFreeze == "N" && (a1.wTranType != "TSO" && a1.wTranType != "CWO") && a1.wExpriedDay < 0
                                                   select a1.wRealOutStanding).Sum();

                    _data.wTtlSettleStatusOutstanding = ((from a1 in pCreditDtl_Filter
                                                          join a2 in _tmpAgentLevel on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                                          where (a1.wTranType != "TSO" && a1.wTranType != "CWO") &&
                                                          a1.wIsFreeze == "N" && a1.wIsCheckOut == "N"
                                                          select a1.wOutstanding).Sum() ?? 0);

                    _data.wTtlIOUStore = ((from a1 in pCreditDtl_Filter
                                           join a2 in _tmpAgentLevel on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                           where (a1.wTranType == "TSO" || a1.wTranType == "CWO") &&
                                           a1.wIsFreeze == "N"
                                           select a1.wOutstanding).Sum() ?? 0) * -1;
                }

                List<GetAgentSummaryCredit_UpLvl_DtlResult> _loop = (from a1 in pCreditDtl_Filter
                                                                     join a2 in _tmpAgentLevel on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                                                     where (a1.wTranType != "TSO" && a1.wTranType != "CWO") && a1.wRealOutStanding != 0 &&
                                                                      a1.wIsFreeze == "N" //&& a1.wIsCheckOut == "Y"
                                                                     select a1).OrderBy(q => q.wCurDateTime).ToList();
                //用月息減 IOU
                foreach (var _CreditDetail in _loop) {
                    if (_CreditHeader.wRealMonthlyInterest > 0) {
                        decimal _tmpRealMonthlyInterest = _CreditHeader.wRealMonthlyInterest;
                        _CreditHeader.wRealMonthlyInterest = _CreditHeader.wRealMonthlyInterest - _CreditDetail.wRealOutStanding;
                        if (_CreditHeader.wRealMonthlyInterest > 0) {
                            _CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _CreditDetail.wRealOutStanding;
                            _CreditDetail.wRealOutStanding = 0;
                        } else if (_CreditHeader.wRealMonthlyInterest < 0) {
                            _CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _tmpRealMonthlyInterest;
                            _CreditDetail.wRealOutStanding = _CreditHeader.wRealMonthlyInterest * -1;
                            _CreditHeader.wRealMonthlyInterest = 0;
                        } else if (_CreditHeader.wRealMonthlyInterest == 0) {
                            _CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _CreditDetail.wRealOutStanding;
                            _CreditDetail.wRealOutStanding = 0;
                        }
                    }
                }

                List<GetAgentSummaryCredit_UpLvl_DtlResult> _loopShare = (from a1 in pCreditDtl_Filter
                                                                          join a2 in _tmpAgentLevel on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                                                          where (a1.wTranType != "TSO" && a1.wTranType != "CWO") && a1.wRealOutStanding != 0 &&
                                                                           a1.wIsFreeze == "N" //&& a1.wIsCheckOut == "Y"
                                                                          select a1).OrderBy(q => q.wCurDateTime).ToList();

                //用下線股本減 IOU
                foreach (var _CreditDetail in _loopShare) {
                    if (_CreditHeader.wRealDLCapital > 0) {
                        decimal _tmpRealDLCapital = _CreditHeader.wRealDLCapital;
                        _CreditHeader.wRealDLCapital = _CreditHeader.wRealDLCapital - _CreditDetail.wRealOutStanding;
                        if (_CreditHeader.wRealDLCapital > 0) {
                            _CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _CreditDetail.wRealOutStanding;
                            _CreditDetail.wRealOutStanding = 0;
                        } else if (_CreditHeader.wRealDLCapital < 0) {
                            _CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _tmpRealDLCapital;
                            _CreditDetail.wRealOutStanding = _CreditHeader.wRealDLCapital * -1;
                            _CreditHeader.wRealDLCapital = 0;
                        } else if (_CreditHeader.wRealDLCapital == 0) {
                            _CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _CreditDetail.wRealOutStanding;
                            _CreditDetail.wRealOutStanding = 0;
                        }
                    }
                }
            }
            return _AgentLvl;
        }

        private Base.BaseService.GetAgentSummaryCredit_IOUPenalty_V2Rp Call_GetAgentSummaryCredit_IOUPenalty_V2(string pAgentCodeIn, char pIsUpAgent, string pMType, string pToCurrCode) {
            var rt = new Base.BaseService.GetAgentSummaryCredit_IOUPenalty_V2Rt() {
                pAgentCodeIn = pAgentCodeIn,
                pIsUpAgent = pIsUpAgent,
                pMType = pMType,
                pCurrCode = pToCurrCode
            };
            return GetAgentSummaryCredit_IOUPenalty_V2(rt);
        }

        private void ReloadShowLst() {
            CloseDetailPage();

            switch (__ShowLst) {
                case "M": // 出M
                    __detailTitleLst = new List<string>();
                    __detailTitleLst.Add(ShowTypeLst.AgentRemark);
                    __detailTitleLst.Add(ShowTypeLst.Customer);
                    __detailTitleLst.Add(ShowTypeLst.CompAllStatus);
                    __detailTitleLst.Add(ShowTypeLst.PointsStatus);
                    __detailTitleLst.Add(ShowTypeLst.SCMCustStatus);
                    //__detailTitleLst.Add(ShowTypeLst.CreditStatus);
                    __detailTitleLst.Add(ShowTypeLst.CreditStatus_V2);
                    __detailTitleLst.Add(ShowTypeLst.CreditControl);
                    __detailTitleLst.Add(ShowTypeLst.LastestWinLoss);
                    __detailTitleLst.Add(ShowTypeLst.RollingAmt);
                    __detailTitleLst.Add(ShowTypeLst.MDBoss);
                    break;

                case "T": // 存/取/轉帳
                    __detailTitleLst = new List<string>();
                    __detailTitleLst.Add(ShowTypeLst.AgentRemark);
                    __detailTitleLst.Add(ShowTypeLst.Customer);
                    __detailTitleLst.Add(ShowTypeLst.CompAllStatus);
                    __detailTitleLst.Add(ShowTypeLst.PointsStatus);
                    __detailTitleLst.Add(ShowTypeLst.SCMCustStatus);
                    //__detailTitleLst.Add(ShowTypeLst.CreditStatus);
                    __detailTitleLst.Add(ShowTypeLst.CreditStatus_V2);
                    __detailTitleLst.Add(ShowTypeLst.RollingAmt);
                    __detailTitleLst.Add(ShowTypeLst.MDBoss);
                    break;

                case "C": // 出佣
                    __detailTitleLst = new List<string>();
                    __detailTitleLst.Add(ShowTypeLst.AgentRemark);
                    __detailTitleLst.Add(ShowTypeLst.Customer);
                    __detailTitleLst.Add(ShowTypeLst.CompAllStatus);
                    __detailTitleLst.Add(ShowTypeLst.PointsStatus);
                    __detailTitleLst.Add(ShowTypeLst.SCMCustStatus);
                    //__detailTitleLst.Add(ShowTypeLst.CreditStatus);
                    __detailTitleLst.Add(ShowTypeLst.CreditStatus_V2);
                    __detailTitleLst.Add(ShowTypeLst.MemberCard);
                    __detailTitleLst.Add(ShowTypeLst.SunPosExp);
                    __detailTitleLst.Add(ShowTypeLst.RollingAmt);
                    __detailTitleLst.Add(ShowTypeLst.MDBoss);
                    break;

                case "O": // 訂務
                    __detailTitleLst = new List<string>();
                    __detailTitleLst.Add(ShowTypeLst.AgentRemark);
                    __detailTitleLst.Add(ShowTypeLst.Customer);
                    __detailTitleLst.Add(ShowTypeLst.CompAllStatus);
                    __detailTitleLst.Add(ShowTypeLst.PointsStatus);
                    __detailTitleLst.Add(ShowTypeLst.SCMCustStatus);
                    //__detailTitleLst.Add(ShowTypeLst.CreditStatus);
                    __detailTitleLst.Add(ShowTypeLst.CreditStatus_V2);
                    __detailTitleLst.Add(ShowTypeLst.LastestWinLoss);
                    __detailTitleLst.Add(ShowTypeLst.MemberCard);
                    __detailTitleLst.Add(ShowTypeLst.SunPosExp);
                    __detailTitleLst.Add(ShowTypeLst.RollingAmt);
                    __detailTitleLst.Add(ShowTypeLst.MDBoss);
                    break;

                case "A": // 全部
                    __detailTitleLst = new List<string>();
                    __detailTitleLst.Add(ShowTypeLst.AgentRemark);
                    __detailTitleLst.Add(ShowTypeLst.Customer);
                    __detailTitleLst.Add(ShowTypeLst.CompAllStatus);
                    __detailTitleLst.Add(ShowTypeLst.PointsStatus);
                    __detailTitleLst.Add(ShowTypeLst.SCMCustStatus);
                    //__detailTitleLst.Add(ShowTypeLst.CreditStatus);
                    __detailTitleLst.Add(ShowTypeLst.CreditStatus_V2);
                    __detailTitleLst.Add(ShowTypeLst.CreditControl);
                    __detailTitleLst.Add(ShowTypeLst.LastestWinLoss);
                    __detailTitleLst.Add(ShowTypeLst.MemberCard);
                    __detailTitleLst.Add(ShowTypeLst.SunPosExp);
                    __detailTitleLst.Add(ShowTypeLst.RollingAmt);
                    __detailTitleLst.Add(ShowTypeLst.AgentDoc);
                    __detailTitleLst.Add(ShowTypeLst.Remittance);
                    __detailTitleLst.Add(ShowTypeLst.MDBoss);
                    break;
            }

            if (!string.IsNullOrEmpty(__ShowLst)) {
                OpenDetailLst();
            }
        }

        public void CreatePopupAgentSummary_List(PopupAgentSummaryListModel pListModel) {
            Messenger.Default.Send(new Base.Model.FunctionMessage {
                pViewType = typeof(View.Popup.PopupAgentSummaryListView),
                pRtnToken = "",
                pParam = pListModel,
                pAuthorized = Authorized,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Popup,
                IsPopupButton = true,
                pActionType = ActionType.NONE,
                IsPopupAutoLocation = true
            });
        }

        private async void Load_CreditSummary_UpLv() {
            try {
                IsBusy_lvAgentSummaryCredit_UpLv = true;

                string _wAgentCodeIn = AgentSummaryData.wAgentCodeIn;

                GetAgentSummary_CreditRt _pRt = new GetAgentSummary_CreditRt() { pAgentCodeIn = _wAgentCodeIn, pIsUpAgent = "Y" };

                var _Task_Credit = __repository.GetAgentSummaryCredit_UpLvlAsync(_pRt);
                var _Task_CreditDtl = __repository.GetAgentSummaryCredit_UpLvl_DtlAsync(_pRt);
                var _Task_AgentLevel = __repository.GetAgentSummaryCredit_UpLvl_AgentLevelAsync(_pRt);

                await Task.WhenAll(_Task_Credit, _Task_CreditDtl, _Task_AgentLevel);

                GetAgentSummaryCredit_UpLvlRp _Credit = await _Task_Credit;
                GetAgentSummaryCredit_UpLvl_DtlRp _CreditDtl = await _Task_CreditDtl;
                GetAgentSummaryCredit_UpLvl_AgentLevelRp _CreditAgentLv = await _Task_AgentLevel;

                if (_Credit.wRecordCount > 0 && _CreditDtl.wRecordCount > 0 && _CreditAgentLv.wRecordCount > 0) {
                    new Task(() => Cal_CreditSummary(_wAgentCodeIn, _Credit.wLst.ToList(), _CreditDtl.wLst.ToList(), _CreditAgentLv.wLst.ToList(), true)).Start();
                }
            } catch (Exception) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            } finally {
                IsBusy_lvAgentSummaryCredit_UpLv = false;
            }
        }

        public async void LoadDLAgentExpCreditPopup(GridView gridView) {
            GetDLAgentExpCreditRp _dlAgentExpCreditRp = await __repository.GetDLAgentExpCredit(new GetDLAgentExpCreditRt() { pAgentCodeIn = __AgentCodeIn });
            if (_dlAgentExpCreditRp.msg == "OK") {
                if (_dlAgentExpCreditRp.wLst.Count() > 0) {
                    CreatePopup(typeof(View.Popup.PopupDLAgentExpCreditListView), "",
                        new PopupDLAgentExpCreditListModel() {
                            pView = gridView,
                            pDataSet = new List<object>(_dlAgentExpCreditRp.wLst),
                            pTitle = Lang.txtDetailInfo,
                            bAgentCodeIn = __AgentCodeIn
                        },
                        true, ActionType.NONE, true);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _dlAgentExpCreditRp.msg);
            }
        }

        private string Convert_10K(decimal? pvalue) {
            return ((decimal)__converter_10K.Convert(pvalue ?? 0, null, null, null)).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }

        private void ResetRemarkOptLstIsSelected() {
            if (RemarkForFuncOptLst != null) {
                foreach (Option _op in RemarkForFuncOptLst) {
                    if (_op.IsSelected == true) {
                        _op.IsSelected = false;
                    }
                }
            }

            if (RemarkForLocationOptLst != null) {
                foreach (Option _op in RemarkForLocationOptLst) {
                    if (_op.IsSelected == true) {
                        _op.IsSelected = false;
                    }

                    if (_op.Key == LoginInfo.wDept) {
                        _op.IsSelected = true;
                    }
                }
            }
        }

        //private Visibility RoleFunctionToVisibility(string pRoleFunction) {
        //    List<RoleFunctionModel> _roleList = LoginInfo.RoleFunctionList;

        //    if (pRoleFunction == null)
        //        return Visibility.Collapsed;

        //    string[] _typeArr = pRoleFunction.Split('|');

        //    if (_typeArr.Count() == 0)
        //        return Visibility.Collapsed;

        //    //Default ActionType Checking, ie. Any ActionType except "MENU"
        //    if (_typeArr.Count() == 1) {
        //        if (_roleList.Where(q => q.wFunctionCd == pRoleFunction && q.wActionType != "MENU").Any())
        //            return Visibility.Visible;
        //        else
        //            return Visibility.Collapsed;
        //    }

        //    //Custom ActionType Checking
        //    if (_roleList.Where(q => q.wFunctionCd == _typeArr[0] && _typeArr.Contains(q.wActionType)).Any())
        //        return Visibility.Visible;
        //    else
        //        return Visibility.Collapsed;

        //}

        private void ChangeShowAgentSummaryAuthButton_ADV() {
            ShowAgentSummaryAuthButton_ADV = !ShowAgentSummaryAuthButton_ADV;
        }

        //借貸追蹤
        private void _ALLIOUTrace_UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    Load_AgentSummary_ALLIOUTrace();
                    break;
            }
        }

        //最近輸贏數翻頁
        private void _LastWinLoss_UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    Load_CustWinLossTran();
                    break;
            }
        }
        private void _PokerLastWinLoss_UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    Load_PokerCustWinLossTran();
                    break;
            }
        }




        //會員卡翻頁
        private void _AgentCard_UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    Load_AgentCard();
                    break;
            }
        }

        //SUNPOS消費
        private void _SunPosExp_UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    Load_SunPosExp();
                    break;
            }
        }

        //匯款概況
        private void _Remittance_UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    Load_Remittance();
                    break;
            }
        }

        private void ReloadAgentSummaryHtml() {
            //Base.BaseService.GetHtmlRp _rightRp = await GetHtml(new Base.BaseService.GetHtmlRt() { pType = "CRM_BAR_RIGHT_URL", pQueryStr = "?agentCodeIn=" + AgentCodeIn });
            //if (_rightRp != null)
            //    CRM_RightBarHtml = _rightRp.HtmlStr;

            //Base.BaseService.GetHtmlRp _topRp = await GetHtml(new Base.BaseService.GetHtmlRt() { pType = "CRM_BAR_TOP_URL", pQueryStr = "?agentCodeIn=" + AgentCodeIn });
            //if (_topRp != null)
            //    CRM_TopBarHtml = _topRp.HtmlStr;

            string _rightBarURL = SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_RIGHT_URL" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
            if (!string.IsNullOrEmpty(_rightBarURL)) {
                _rightBarURL += "?agentCodeIn=" + AgentCodeIn + SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_URL_EXTRA" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
                CRM_RightBarURL = _rightBarURL;
            }

            string _topBarURL = SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_TOP_URL" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
            if (!string.IsNullOrEmpty(_topBarURL)) {
                _topBarURL += "?agentCodeIn=" + AgentCodeIn + SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_URL_EXTRA" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
                CRM_TopBarURL = _topBarURL;
            }
        }

        private async void PopUpAgentRemark(string pAgentCodeIn) {

            var _AgentRemarkResult = new List<Base.BaseService.GetAgentRemarkHisForAgentSummayResult>();

            GetAgentRemarkHistoryRp _agentRemarkHistoryRp = await __repository.GetAgentRemarkHistoryListAsync(new GetAgentRemarkHistoryRt() {
                pAgentCodeIn = pAgentCodeIn,
                pCompNo = LoginInfo.wCompNo,
                pUserRid = LoginInfo.wUserRid ?? 0,
                pForFunc = "",
                pLocation = ""
            });

            if (_agentRemarkHistoryRp.mLst != null)
                _agentRemarkHistoryRp.mLst.ToList().ForEach(e => _AgentRemarkResult.Add(e.CastWithPropertyNames<Base.BaseService.GetAgentRemarkHisForAgentSummayResult>()));

            new Task(() => CreatePopup_AgentRemark(pAgentCodeIn, _AgentRemarkResult.ToArray())).Start();
        }

        private async void Load_AgentIdentity() {
            ShowCelebrity = false;
            ShowSpecialAcct = false;

            try {
                GetAgentIdentityLstRp _u = await __repository.GetAgentIdentityLst(new GetAgentIdentityLstRt() { pAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn, pDeptRid = LoginInfo.wDeptRid ?? 0 });

                if (_u.msg == "OK") {
                    AgentIdentityLstData = new List<GetAgentIdentityLstResult>(_u.wLst);

                    ShowCelebrity = AgentIdentityLstData.Where(m => m.wType == "CELEBRITY").Any();
                    ShowSpecialAcct = AgentIdentityLstData.Where(m => m.wType == "SPECIAL_ACCT").Any();
                    ShowHighlyValued = AgentIdentityLstData.Where(m => m.wType == "HIGHLY_VALUED").Any();
                    HighlyValuedRemark = AgentIdentityLstData.Where(m => m.wType == "HIGHLY_VALUED").FirstOrDefault()?.wRemark;  //2019-07-16 OP#30769,鼠標移過加上提示
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }

        }

        #endregion Function
    }

    public class ShowTypeLst {



        public static string AGENT_SUMMARY = "AGENT_SUMMARY";

        /// <summary>
        /// 戶口備註
        /// </summary>
        public static string AgentRemark = "AGENTREMARK";

        /// <summary>
        /// 相關客人
        /// </summary>
        public static string Customer = "CUSTOMER";

        /// <summary>
        /// 集團概況
        /// </summary>
        public static string CompAllStatus = "COMPALLSTATUS";

        /// <summary>
        /// 積分概況
        /// </summary>
        public static string PointsStatus = "POINTSSTATUS";

        /// <summary>
        /// SCM客人概況
        /// </summary>
        public static string SCMCustStatus = "SCMCUSTSTATUS";

        /// <summary>
        /// 信貸額概況
        /// </summary>
        public static string CreditStatus = "CREDITSTATUS";

        /// <summary>
        /// 信貸監控
        /// </summary>
        public static string CreditControl = "CREDITCONTROL";

        /// <summary>
        /// 最近輸贏數
        /// </summary>
        public static string LastestWinLoss = "LASTESTWINLOSS";

        /// <summary>
        /// 會員卡
        /// </summary>
        public static string MemberCard = "MEMBERCARD";

        /// <summary>
        /// SUNPOS消費
        /// </summary>
        public static string SunPosExp = "SUNPOSEXP";

        /// <summary>
        /// 轉碼概況
        /// </summary>
        public static string RollingAmt = "ROLLINGAMT";

        /// <summary>
        /// 戶口文件
        /// </summary>
        public static string AgentDoc = "AGENTDOC";

        /// <summary>
        /// 信貸額概況 V2
        /// </summary>
        public static string CreditStatus_V2 = "CREDITSTATUS_V2";

        /// <summary>
        /// 匯款概況
        /// </summary>
        public static string Remittance = "REMITTANCE";

        /// <summary>
        /// MDBOSS
        /// </summary>
        public static string MDBoss = "MDBOSS";


    }

    public class AgentSummaryDetailLstModel : ModelBase {
        public bool pIsDetailLst { get; set; }
    }

    public class AgentFollowListItem {
        public UcAgentFollowViewModel UcAgentFollowVM { get; set; }
    }

    public class AgentSearchRequest {
        public string pSMSType { get; set; }
        public string pAgentCodeIn { get; set; }
        public long? pUpdBy { get; set; }
        public DateTime pUpdDT { get; set; }
    }

    public class AgentMonitorRequest {
        public string pSMSType { get; set; }
        public string pAgentCodeIn { get; set; }
        public long? pUpdBy { get; set; }
        public DateTime pUpdDT { get; set; }
        public string pMachineName { get; set; }
        public int pCompNo { get; set; }

    }


}
