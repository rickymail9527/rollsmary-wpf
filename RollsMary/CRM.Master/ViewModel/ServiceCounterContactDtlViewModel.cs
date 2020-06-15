using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.OptionLst;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Text.RegularExpressions;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    public class ServiceCounterContactDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ServiceCounterContactDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel()); }
        }

        private GetServiceCounterContactResult __oldServiceCounterContactResult = new GetServiceCounterContactResult { };
        private GetServiceCounterContactResult __serviceCounterContactResult;
        public GetServiceCounterContactResult ServiceCounterContactResult {
            get { return __serviceCounterContactResult ?? (__serviceCounterContactResult = new GetServiceCounterContactResult { }); }
            set { Set(() => ServiceCounterContactResult, ref __serviceCounterContactResult, value); }
        }

        private ObservableCollection<Option> __contactTypeLst;
        public ObservableCollection<Option> ContactTypeLst {
            get { return __contactTypeLst ?? (__contactTypeLst = new ObservableCollection<Option> { }); }
            set { Set(() => ContactTypeLst, ref __contactTypeLst, value); }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return __departmentLst ?? (__departmentLst = new ObservableCollection<Option> { }); }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }

        private string __telephone;
        public string Telephone {
            get { return __telephone; }
            set {
                if (!string.IsNullOrEmpty(value) && Regex.IsMatch(value, "^[0-9]*$"))
                    CRM.Share.Helper.Utils.SetTelCountryCode(ref value);

                Set(() => Telephone, ref __telephone, value);
            }
        }
        #endregion

        #region CONSTRUCTOR
        public ServiceCounterContactDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SERVICECOUNTERCONTACTDTL;
            ModuleTitle = "SERVICECOUNTERCONTACTDTL";
            TitleName = Lang.typeSERVICECOUNTERCONTACTDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private void OnLoaded() {
            this.LoadDropDownData();

            __oldServiceCounterContactResult = ParamIn.bData as GetServiceCounterContactResult;
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ServiceCounterContactResult.wSeriverCounterRid = __oldServiceCounterContactResult.wSeriverCounterRid;

            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                ServiceCounterContactResult.RowID = __oldServiceCounterContactResult.RowID;
                ServiceCounterContactResult.wSeriverCounterRid = __oldServiceCounterContactResult.wSeriverCounterRid;
                ServiceCounterContactResult.wDepartmentCode = __oldServiceCounterContactResult.wDepartmentCode;
                ServiceCounterContactResult.wContactType = __oldServiceCounterContactResult.wContactType;
                ServiceCounterContactResult.wTel = __oldServiceCounterContactResult.wTel;
                ServiceCounterContactResult.wEmail = __oldServiceCounterContactResult.wEmail;
                ServiceCounterContactResult.wIsUsingApp = __oldServiceCounterContactResult.wIsUsingApp;
                ServiceCounterContactResult.wSeqNo = __oldServiceCounterContactResult.wSeqNo;

                UcUpdatedbyVM.IsShow = true;
                UcUpdatedbyVM.wCreateDate = __oldServiceCounterContactResult.wCrtDt;
                UcUpdatedbyVM.wCreatedByCName = __oldServiceCounterContactResult.wCreatedByCName;
                UcUpdatedbyVM.wUpdDt = __oldServiceCounterContactResult.wUpdDt;
                UcUpdatedbyVM.wUpdByCName = __oldServiceCounterContactResult.wUpdByCName;

                Telephone = __oldServiceCounterContactResult.wTel;
            }

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(ServiceCounterContactResult.wDepartmentCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wDepartmentCode));
                return false;
            } else if (string.IsNullOrWhiteSpace(ServiceCounterContactResult.wContactType)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wContactType));
                return false;
            } else if (string.IsNullOrWhiteSpace(Telephone)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wTel));
                return false;
            } else if (string.IsNullOrWhiteSpace(ServiceCounterContactResult.wEmail)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wEmail));
                return false;
            } else if (!new Regex(@"^([\w\.\-]+)@([\w\-]+)((\.(\w){2,3})+)$").IsMatch(ServiceCounterContactResult.wEmail)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFiledInputWorng, Lang.wEmail));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new SetServiceCounterContactRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetServiceCounterContactResult{
                            RowID = ServiceCounterContactResult.RowID,
                            wSeriverCounterRid = ServiceCounterContactResult.wSeriverCounterRid,
                            wContactType = ServiceCounterContactResult.wContactType,
                            wDepartmentCode = ServiceCounterContactResult.wDepartmentCode,
                            wEmail = ServiceCounterContactResult.wEmail,
                            wIsUsingApp = 'N',
                            wTel = Telephone,
                            wUpdBy = pUpdBy
                        }
                    };


                    var _rp = await Task.Run(() => __repository.SetServiceCounterContact(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, string.Format("{0} - {1}", ParamIn.bActionType.ToString(), Lang.global_msgSuccess));

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", ParamIn.bActionType.ToString(), _rp?.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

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

        #region PRIVATE FUNCTION
        private void LoadDropDownData() {
            DepartmentLst.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
            ContactTypeLst.AddRange(LookupLst.Get("CONTACT_TYPE"));
        }

        private bool CompareSeviceCounterContactDtl() {
            if (ServiceCounterContactResult.wContactType != __oldServiceCounterContactResult.wContactType)
                return true;
            else if (ServiceCounterContactResult.wDepartmentCode != __oldServiceCounterContactResult.wDepartmentCode)
                return true;
            else if (ServiceCounterContactResult.wEmail != __oldServiceCounterContactResult.wEmail)
                return true;
            else if (ServiceCounterContactResult.wIsUsingApp != __oldServiceCounterContactResult.wIsUsingApp)
                return true;
            else if (ServiceCounterContactResult.wSeqNo != __oldServiceCounterContactResult.wSeqNo)
                return true;
            else if (ServiceCounterContactResult.wSeriverCounterRid != __oldServiceCounterContactResult.wSeriverCounterRid)
                return true;
            else if (Telephone != __oldServiceCounterContactResult.wTel)
                return true;

            return false;
        }
        #endregion
    }
}
