using CRM.Master.MasterService;
using CRM.Master.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    public class TaskSheetTypeDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__taskSheetTypeResult != null) {
                __taskSheetTypeResult.PropertyChanged -= TaskSheetTypeResult_PropertyChanged;
                __taskSheetTypeResult = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TaskSheetTypeDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELD
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private GetTaskSheetTypeLstResult __oldTaskSheetTypeResult = new GetTaskSheetTypeLstResult { wStatus = 'A', wDepartmentCode = LoginInfo.wDept };
        private GetTaskSheetTypeResult __taskSheetTypeResult;
        public GetTaskSheetTypeResult TaskSheetTypeResult {
            get {
                if (__taskSheetTypeResult == null) {
                    __taskSheetTypeResult = new GetTaskSheetTypeResult { wStatus = 'A', wDepartmentCode = LoginInfo.wDept };
                    __taskSheetTypeResult.PropertyChanged += TaskSheetTypeResult_PropertyChanged;
                }

                return __taskSheetTypeResult;
            }
            set {
                if (Set(() => TaskSheetTypeResult, ref __taskSheetTypeResult, value) && value != null) {
                    __taskSheetTypeResult.PropertyChanged -= TaskSheetTypeResult_PropertyChanged;
                    __taskSheetTypeResult.PropertyChanged += TaskSheetTypeResult_PropertyChanged;
                }
            }
        }

        private GetTaskSheetTypeForOption_MasterResult[] __deptParentCodeLst;
        private ObservableCollection<Option> __parentCodeLst;
        public ObservableCollection<Option> ParentCodeLst {
            get { return __parentCodeLst; }
            set { Set(() => ParentCodeLst, ref __parentCodeLst, value); }
        }

        private bool __isEnabled = true;
        public bool IsEnabled {
            get { return __isEnabled; }
            set { Set(() => IsEnabled, ref __isEnabled, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public TaskSheetTypeDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CRM_TASKSHEETTYPEDTL;
            ModuleTitle = "TASKSHEETTYPEDTL";
            TitleName = Lang.typeCRM_TASKSHEETTYPEDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            await this.LoadDropDownData();

            this.IsEnabled = ParamIn.bActionType == ActionType.INSERT;

            if (ParamIn.bActionType == ActionType.UPDATE) {
                __oldTaskSheetTypeResult = ParamIn.bData as GetTaskSheetTypeLstResult;

                if (__oldTaskSheetTypeResult != null) {
                    await this.LoadData(__oldTaskSheetTypeResult.wDepartmentCode, __oldTaskSheetTypeResult.wCode);

                    this.IsActive = TaskSheetTypeResult.wStatus == 'A';

                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            this.LoadParentCode(TaskSheetTypeResult.wDepartmentCode);
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(TaskSheetTypeResult.wDepartmentCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wDepartment));
                return false;
            }

            if (string.IsNullOrWhiteSpace(TaskSheetTypeResult.wCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCode));
                return false;
            }

            if (ParamIn.bActionType == ActionType.UPDATE && !string.IsNullOrWhiteSpace(TaskSheetTypeResult.wParentCode)) {
                if (__deptParentCodeLst?.Count(item => item.wDepartmentCode == __oldTaskSheetTypeResult.wDepartmentCode && item.wParentCode == __oldTaskSheetTypeResult.wCode) > 0) {
                    ShowMessage(DialogType.Caution, Lang.global_msgItemExist);
                    return false;
                }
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

                    var _rt = new SetTaskSheetTypeRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                         new SetTaskSheetTypeResult {
                            wDepartmentCode = TaskSheetTypeResult.wDepartmentCode,
                            wCode = TaskSheetTypeResult.wCode,
                            wParentCode = TaskSheetTypeResult.wParentCode,
                            wTitle = TaskSheetTypeResult.wTitle,
                            wStatus = TaskSheetTypeResult.wStatus,
                            wUpdBy = pUpdBy
                        }
                    };

                    var _rtn = await Task.Run(() => __repository.SetTaskSheetType(_rt, ParamIn.bActionType));
                    if (_rtn.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, e.Message);
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareTaskSheetTypeDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }
        #endregion

        #region PROPERTY CHANGED
        private void TaskSheetTypeResult_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wDepartmentCode":
                    this.LoadParentCode(TaskSheetTypeResult.wDepartmentCode);
                    break;
                default:
                    break;
            }
        }
        #endregion

        #region PRIVATE FUNCTION
        private async Task LoadDropDownData() {
            var _rt = new GetTaskSheetTypeForOptionRt() {
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Run(() => __repository.GetTaskSheetTypeForOption(_rt));
            __deptParentCodeLst = _rp?.wLst;
        }

        private async Task LoadData(string pDepartmentCode, string pCode) {
            var _rt = new GetTaskSheetTypeRt {
                pDepartmentCode = pDepartmentCode,
                pCode = pCode,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Run(() => __repository.GetTaskSheetType(_rt));
            if (_rp?.msg == "OK") {
                TaskSheetTypeResult = _rp.wLst.FirstOrDefault();
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private void LoadParentCode(string pDept) {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            //排除与副类型相同的类型（一个类型不能同时是父类型和副类型）
            _lst.AddRange(__deptParentCodeLst.Where(item => item.wDepartmentCode == pDept && string.IsNullOrWhiteSpace(item.wParentCode) && item.wCode != TaskSheetTypeResult.wCode).Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode, IsEnabled = item.wStatus == 'A' }));

            ParentCodeLst = _lst;
        }

        private bool CompareTaskSheetTypeDtl() {
            if (TaskSheetTypeResult.wCode != __oldTaskSheetTypeResult.wCode)
                return true;
            else if (TaskSheetTypeResult.wDepartmentCode != __oldTaskSheetTypeResult.wDepartmentCode)
                return true;
            if (TaskSheetTypeResult.wStatus != __oldTaskSheetTypeResult.wStatus)
                return true;
            if (TaskSheetTypeResult.wTitle != __oldTaskSheetTypeResult.wTitle)
                return true;
            if (TaskSheetTypeResult.wParentCode != __oldTaskSheetTypeResult.wParentCode)
                return true;

            return false;
        }
        #endregion
    }
}