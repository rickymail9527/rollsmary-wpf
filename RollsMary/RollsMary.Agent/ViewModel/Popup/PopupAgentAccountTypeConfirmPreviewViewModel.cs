using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.Popup {
    public class PopupAgentAccountTypeConfirmPreviewViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupAgentAccountTypeConfirmPreviewViewModel>(TypeKey);
        }

        private IAgentRepository __repository;

        public PopupAgentAccountTypeConfirmPreviewViewModel(IAgentRepository pRepository) {
            __repository = pRepository;
        }

        private UcAgentViewModel _UcAgentCodeVM;
        public UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentCodeVM.IsShowAgentRemark = false;
                }
                return _UcAgentCodeVM;
            }
        }


        #region Command
        private ICommand _ConfirmCommand;
        public ICommand ConfirmCommand {
            get {
                if (_ConfirmCommand == null) {
                    _ConfirmCommand = new RelayCommand(() => OnConfirmCommand());
                }
                return _ConfirmCommand;
            }
        }


        private ICommand _CancelCommand;
        public ICommand CancelCommand {
            get {
                if (_CancelCommand == null) {
                    _CancelCommand = new RelayCommand(() => OnCancelCommand());
                }
                return _CancelCommand;
            }
        }

        #endregion

        #region getters and setters
        private SetProcessManualAgentAccountTypeV4Result _AgentAccountTypeData;
        public SetProcessManualAgentAccountTypeV4Result AgentAccountTypeData {
            get {
                return _AgentAccountTypeData;
            }
            set {
                Set(() => AgentAccountTypeData, ref _AgentAccountTypeData, value);
            }
        }

        private string __AccountType_Org;
        public string AccountType_Org {
            get { return __AccountType_Org; }
            set {
                Set(() => AccountType_Org, ref __AccountType_Org, value);
            }
        }

        private string __AccountType_New;
        public string AccountType_New {
            get { return __AccountType_New; }
            set {
                Set(() => AccountType_New, ref __AccountType_New, value);
            }
        }


        private string __LevelDate_Org;
        public string LevelDate_Org {
            get { return __LevelDate_Org; }
            set {
                Set(() => LevelDate_Org, ref __LevelDate_Org, value);
            }
        }

        private string __RsLevelDate_New;
        public string RsLevelDate_New {
            get { return __RsLevelDate_New; }
            set {
                Set(() => RsLevelDate_New, ref __RsLevelDate_New, value);
            }
        }

        private string __MemberDate_Org;
        public string MemberDate_Org {
            get { return __MemberDate_Org; }
            set {
                Set(() => MemberDate_Org, ref __MemberDate_Org, value);
            }
        }

        private string __RsMemberData_New;
        public string RsMemberData_New {
            get { return __RsMemberData_New; }
            set {
                Set(() => RsMemberData_New, ref __RsMemberData_New, value);
            }
        }

        private GetLookUpItemListByTypesResult[] _SpecApprovalTypeLst;
        public GetLookUpItemListByTypesResult[] SpecApprovalTypeLst {
            get { return _SpecApprovalTypeLst; }
            set {
                Set(() => SpecApprovalTypeLst, ref _SpecApprovalTypeLst, value);
            }
        }


        private string __SpecApprovalType;
        public string SpecApprovalType {
            get { return __SpecApprovalType; }
            set {
                Set(() => SpecApprovalType, ref __SpecApprovalType, value);
            }
        }

        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPAGENTACCOUNTTYPECONFIRMPREVIEW;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {

                GetLookUpItemListByTypes();
                AgentAccountTypeData = ParamIn.bData as SetProcessManualAgentAccountTypeV4Result;
                UcAgentCodeVM.wAgentCodeIn = AgentAccountTypeData.AgentCodeIn;
                AccountType_Org = Share.Global.OptionLst.AgentAccountTypeLst.Options_All.Where(x => x.Key.Equals(AgentAccountTypeData.AccountType_Org)).Select(x => x.Title).FirstOrDefault();
                AccountType_New = Share.Global.OptionLst.AgentAccountTypeLst.Options_All.Where(x => x.Key.Equals(AgentAccountTypeData.AccountType_New)).Select(x => x.Title).FirstOrDefault();
                LevelDate_Org = DateStr(AgentAccountTypeData.LevelDate_Org);
                RsLevelDate_New = DateStr(AgentAccountTypeData.RsLevelDate_New);
                MemberDate_Org = DateStr(AgentAccountTypeData.MemberDate_Org);
                RsMemberData_New = DateStr(AgentAccountTypeData.RsMemberData_New);
                SpecApprovalType = string.IsNullOrEmpty(AgentAccountTypeData.SpecApprovalType) ? "" : SpecApprovalTypeLst.Where(r => r.RecCode.Equals(AgentAccountTypeData.SpecApprovalType)).FirstOrDefault().Title;

            }
            base.Preload();
        }

        #endregion

        #region private function
        private void OnConfirmCommand() {
            Run_CloseCommand(true);
        }

        private void OnCancelCommand() {
            base.Run_CloseCommand();
        }

        private void GetLookUpItemListByTypes() {
            var lookUpItemRt = new GetLookUpItemListByTypesRt();
            lookUpItemRt.pRecTypes = string.Format("|{0}|{1}|", LookupType.ACCTYPE_SPEC_APPROVAL_TYPE, LookupType.ACCTYPE_SPEC_APPROVAL_DN_TYPE);
            var lookUpItemRp = __repository.GetLookUpItemListByTypes(lookUpItemRt);
            if (lookUpItemRp.wResult != null) {
                if (ParamIn.bType == "Y") {
                    SpecApprovalTypeLst = lookUpItemRp.wResult[LookupType.ACCTYPE_SPEC_APPROVAL_TYPE];
                } else {
                    SpecApprovalTypeLst = lookUpItemRp.wResult[LookupType.ACCTYPE_SPEC_APPROVAL_DN_TYPE];
                }
            }
        }


        private string DateStr(DateTime? pDate) {
            DateTime? _wDate = pDate;
            string _wDateStr = string.Empty;
            if (_wDate != null) {
                _wDateStr = ((DateTime)_wDate).ToString(ConstantString.STR_DATE);
                if (_wDateStr == ConstantString.STR_VALID_DATE_PERMANENT) {
                    _wDateStr = Lang.DatePermanent;
                }
            }
            return _wDateStr;
        }

        #endregion
    }
}
