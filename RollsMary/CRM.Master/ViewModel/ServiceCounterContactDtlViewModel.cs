using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Text.RegularExpressions;

namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class ServiceCounterContactDtlViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ServiceCounterContactDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        private System.Text.RegularExpressions.Regex regex = new System.Text.RegularExpressions.Regex(@"^([\w\.\-]+)@([\w\-]+)((\.(\w){2,3})+)$");
        private string _pattern = @"\+{1}([0-9]{1,3})-[0-9]*$\;?";
        private string _pattern1 = "^[0-9]*$";


        #region private properties
        private IMasterRepository _repository;
        private GetServiceCounterContactResult _oldServiceCounterContactResult;
        #endregion private properties

        private ObservableCollection<Option> _contactTypeLst;
        public ObservableCollection<Option> ContactTypeLst {
            get { return this._contactTypeLst; }
            set {
                Set(() => ContactTypeLst, ref _contactTypeLst, value);
            }
        }

        private ObservableCollection<Option> _departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this._departmentLst; }
            set {
                Set(() => DepartmentLst, ref _departmentLst, value);
            }
        }

        private string _telephone;
        public string Telephone {
            get { return this._telephone; }
            set {
                if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern1)) {
                    CRM.Share.Helper.Utils.SetTelCountryCode(ref value);
                }
                Set(() => Telephone, ref _telephone, value);
            }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                }
                return __ucUpdatedbyVM;
            }
        }

        private GetServiceCounterContactResult _ServiceCounterContactResultData;
        public GetServiceCounterContactResult ServiceCounterContactResultData {
            get { return _ServiceCounterContactResultData; }
            set {
                Set(() => ServiceCounterContactResultData, ref _ServiceCounterContactResultData, value);
            }
        }

        public ServiceCounterContactDtlViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SERVICECOUNTERCONTACTDTL;
            ModuleTitle = "SERVICECOUNTERCONTACTDTL";
            TitleName = Lang.typeSERVICECOUNTERCONTACTDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            _oldServiceCounterContactResult = new GetServiceCounterContactResult();
            ServiceCounterContactResultData = new GetServiceCounterContactResult();
            GetServiceCounterContactResult _serviceCounterContactResult = ParamIn.bData as GetServiceCounterContactResult;
            _oldServiceCounterContactResult = ParamIn.bData as GetServiceCounterContactResult;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (_serviceCounterContactResult != null) {
                    ServiceCounterContactResultData.RowID = _serviceCounterContactResult.RowID;
                    ServiceCounterContactResultData.wSeriverCounterRid = _serviceCounterContactResult.wSeriverCounterRid;
                    ServiceCounterContactResultData.wDepartmentCode = _serviceCounterContactResult.wDepartmentCode;
                    ServiceCounterContactResultData.wContactType = _serviceCounterContactResult.wContactType;
                    ServiceCounterContactResultData.wTel = Telephone = _serviceCounterContactResult.wTel;
                    ServiceCounterContactResultData.wEmail = _serviceCounterContactResult.wEmail;
                    ServiceCounterContactResultData.wIsUsingApp = _serviceCounterContactResult.wIsUsingApp;
                    ServiceCounterContactResultData.wSeqNo = _serviceCounterContactResult.wSeqNo;
                    UcUpdatedbyVM.wUpdByCName = _serviceCounterContactResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _serviceCounterContactResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _serviceCounterContactResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _serviceCounterContactResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ObservableCollection<GetExpenseType_MasterResult> record = ParamIn.bData as ObservableCollection<GetExpenseType_MasterResult>;
                if (record != null && record.Count > 0) {
                    ServiceCounterContactResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir

                } else {
                    ServiceCounterContactResultData.wSeqNo = 1;

                }
                _oldServiceCounterContactResult.wSeqNo = ServiceCounterContactResultData.wSeqNo;
            } else {
                ServiceCounterContactResultData.wIsUsingApp = 'N';
                ServiceCounterContactResultData.wSeriverCounterRid = _serviceCounterContactResult.wSeriverCounterRid;
                _oldServiceCounterContactResult.wIsUsingApp = ServiceCounterContactResultData.wIsUsingApp;
                _oldServiceCounterContactResult.wSeriverCounterRid = ServiceCounterContactResultData.wSeriverCounterRid;
            }

            LoadData();


            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            ServiceCounterContactResultData = new GetServiceCounterContactResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(ServiceCounterContactResultData.wDepartmentCode) || ServiceCounterContactResultData.wDepartmentCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wServiceCounterContact, " " + Lang.wDepartmentCode)));
                return false;
            } else if (string.IsNullOrEmpty(ServiceCounterContactResultData.wContactType) || ServiceCounterContactResultData.wContactType.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wServiceCounterContact, " " + Lang.wContactType)));
                return false;
            } else if (string.IsNullOrEmpty(Telephone) || Telephone.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wServiceCounterContact, " " + Lang.wTel)));
                return false;
            } else if (string.IsNullOrEmpty(ServiceCounterContactResultData.wEmail) || ServiceCounterContactResultData.wEmail.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wServiceCounterContact, " " + Lang.wEmail)));
                return false;
            } else if (!regex.IsMatch(ServiceCounterContactResultData.wEmail)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFiledInputWorng, string.Concat(Lang.wServiceCounterContact, " " + Lang.wEmail)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                ServiceCounterContactResultData.wCrtDt = DateTime.Now;
                ServiceCounterContactResultData.wCrtBy = base.UpdateUserRid ?? 0;
                ServiceCounterContactResultData.wUpdDt = DateTime.Now;
                ServiceCounterContactResultData.wUpdBy = base.UpdateUserRid ?? 0;
                ServiceCounterContactResultData.wIsUsingApp = 'N';
                ServiceCounterContactResultData.wTel = Telephone;
                ServiceCounterContactResultData.DepartmentTitle = DepartmentLst.FirstOrDefault(obj => obj.Key == ServiceCounterContactResultData.wDepartmentCode).Title;
                ServiceCounterContactResultData.ContactTitle = ContactTypeLst.FirstOrDefault(obj => obj.Key == ServiceCounterContactResultData.wContactType).Title;
                ParamIn.bData = ServiceCounterContactResultData;
                ParamOut = ParamIn;
                Run_CloseCommand(true);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter Contact", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareSeviceCounterContactDtl();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion
        #endregion
        private bool CompareSeviceCounterContactDtl() {

            if (ServiceCounterContactResultData.wContactType != _oldServiceCounterContactResult.wContactType)
                return true;
            else if (ServiceCounterContactResultData.wDepartmentCode != _oldServiceCounterContactResult.wDepartmentCode)
                return true;
            else if (ServiceCounterContactResultData.wEmail != _oldServiceCounterContactResult.wEmail)
                return true;
            else if (ServiceCounterContactResultData.wIsUsingApp != _oldServiceCounterContactResult.wIsUsingApp)
                return true;
            else if (ServiceCounterContactResultData.wSeqNo != _oldServiceCounterContactResult.wSeqNo)
                return true;
            else if (ServiceCounterContactResultData.wSeriverCounterRid != _oldServiceCounterContactResult.wSeriverCounterRid)
                return true;
            else if (Telephone != _oldServiceCounterContactResult.wTel)
                return true;

            return false;
        }

        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        private void LoadData() {
            IsBusy = true;
            try {
                DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
                ContactTypeLst = Helper.Utils.GetLookupList("CONTACT_TYPE");
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

    }
}
