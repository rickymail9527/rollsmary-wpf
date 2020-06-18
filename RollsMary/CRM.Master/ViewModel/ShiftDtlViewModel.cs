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
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    public class ShiftDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShiftDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELD
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel { IsShow = false }); }
        }

        private GetShiftLstResult __oldShiftResult = new GetShiftLstResult { wStatus = 'A' };
        private GetShiftLstResult __shiftResult;
        public GetShiftLstResult ShiftResult {
            get { return __shiftResult ?? (__shiftResult = new GetShiftLstResult { wStatus = 'A' }); }
            set { Set(() => ShiftResult, ref __shiftResult, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst ?? (__statusLst = new ObservableCollection<Option>()); }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return __departmentLst ?? (__departmentLst = new ObservableCollection<Option>()); }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }

        private Option __selectedDepartment;
        public Option SelectedDepartment {
            get { return __selectedDepartment; }
            set {
                Set(() => SelectedDepartment, ref __selectedDepartment, value);
                ShiftResult.wDepartmentCd = (value?.Key).IsNull(string.Empty);
            }
        }
        private string __departmentName;
        public string DepartmentName {
            get { return __departmentName; }
            set { Set(() => DepartmentName, ref __departmentName, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public ShiftDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SHIFTDTL;
            ModuleTitle = "SHIFTDTL";
            TitleName = Lang.typeSHIFT_Core;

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

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                __oldShiftResult = (GetShiftLstResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);

                if (__oldShiftResult != null) {
                    ShiftResult.RowID = __oldShiftResult.RowID;
                    ShiftResult.wName = __oldShiftResult.wName;
                    ShiftResult.wCode = __oldShiftResult.wCode;
                    ShiftResult.wDepartmentCd = __oldShiftResult.wDepartmentCd;
                    ShiftResult.wSeqNo = __oldShiftResult.wSeqNo;
                    ShiftResult.wStatus = __oldShiftResult.wStatus;

                    UcUpdatedbyVM.IsShow = true;
                    UcUpdatedbyVM.wCreateDate = __oldShiftResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = __oldShiftResult.wCreatedByCName;
                    UcUpdatedbyVM.wUpdDt = __oldShiftResult.wUpdDt;
                    UcUpdatedbyVM.wUpdByCName = __oldShiftResult.wUpdByCName;

                    IsActive = ShiftResult.wStatus == 'A';

                    SelectedDepartment = DepartmentLst.FirstOrDefault(item => item.Key == ShiftResult.wDepartmentCd);

                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //部門
            if (SelectedDepartment == null && !string.IsNullOrWhiteSpace(DepartmentName)) {
                SelectedDepartment = DepartmentLst.FirstOrDefault(item => item.Title == DepartmentName);
                if (SelectedDepartment == null) {
                    DepartmentName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wDepartment)));
                    return false;
                }
            }

            if (string.IsNullOrWhiteSpace(ShiftResult.wDepartmentCd)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wShift, " " + Lang.msgDepartmentError)));
                return false;
            } else if (string.IsNullOrWhiteSpace(ShiftResult.wName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShift, " " + Lang.wShiftPeriod)));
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

                    var _rt = new SetShiftRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetShiftResult {
                             RowID = ShiftResult.RowID,
                             wName = ShiftResult.wName,
                             wCode = ShiftResult.wCode.IsNull(string.Empty),
                             wDepartmentCd = ShiftResult.wDepartmentCd,
                             wStatus = ShiftResult.wStatus,
                             wUpdBy = pUpdBy,
                         }
                    };

                    var _rp = await Task.Run(() => __repository.SetShift(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, string.Format("{0} - {1}", ParamIn.bActionType.ToString(), Lang.global_msgSuccess));

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wShift, ParamIn.bActionType.ToString(), _rp?.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wShift, ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareShiftDtl();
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
            StatusLst.AddRange(LookupLst.Get("COMMON_STATUS", false));
            DepartmentLst.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept.Select(item => new Option { Title = item.Key.Trim() + " - " + item.Title.Trim(), Key = item.Key }));
        }

        private bool CompareShiftDtl() {
            if (__oldShiftResult.RowID != ShiftResult.RowID)
                return true;
            else if (__oldShiftResult.wCode != ShiftResult.wCode)
                return true;
            else if (__oldShiftResult.wDepartmentCd != ShiftResult.wDepartmentCd)
                return true;
            else if (__oldShiftResult.wName != ShiftResult.wName)
                return true;
            else if (__oldShiftResult.wStatus != ShiftResult.wStatus)
                return true;
            return false;
        }
        #endregion
    }
}
