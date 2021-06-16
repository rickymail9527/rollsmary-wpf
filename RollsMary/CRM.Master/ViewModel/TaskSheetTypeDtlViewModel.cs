using CRM.Master.MasterService;
using CRM.Master.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;

namespace CRM.Master.ViewModel {
    public class TaskSheetTypeDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_TaskSheetTypeResult != null) {
                _TaskSheetTypeResult.PropertyChanged -= _TaskSheetTypeResult_PropertyChanged;
                _TaskSheetTypeResult = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TaskSheetTypeDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMasterRepository _repository;
        GetTaskSheetTypeLstResult _oldTaskSheetTypeLstResult;
        #endregion private properties

        #region Constructor
        public TaskSheetTypeDtlViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }
        #endregion
        private ObservableCollection<Option> __parentCodeLst;
        public ObservableCollection<Option> ParentCodeLst {
            get { return this.__parentCodeLst; }
            set {
                Set(() => ParentCodeLst, ref __parentCodeLst, value);
            }
        }

        private ObservableCollection<Option> _codeLst;
        public ObservableCollection<Option> CodeLst {
            get { return this._codeLst; }
            set {
                Set(() => CodeLst, ref _codeLst, value);
            }
        }

        private string _wDepartmentCode = "";
        private string _wParentCode = "";
        private string _wCode = "";
        private string _wStatus = "";

        public string wDepartmentCode {
            get {
                return _wDepartmentCode;
            }
            set {
                _wDepartmentCode = value;
            }
        }
        public string wParentCode {
            get {
                return _wParentCode;
            }
            set {
                _wParentCode = value;
            }
        }
        public string wCode {
            get {
                return _wCode;
            }
            set {
                _wCode = value;
            }
        }
        public string wStatus {
            get {
                return _wStatus;
            }
            set {
                _wStatus = value;
            }
        }

        private bool _wIsEnabled;
        public bool wIsEnabled {
            get { return _wIsEnabled; }
            set { this.Set(() => wIsEnabled, ref _wIsEnabled, value); }
        }
        private bool __isActive = true;
        public bool IsActive {
            get { return this.__isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRM_TASKSHEETTYPEDTL;
            SetDtlTitleName(Lang.typeCRM_TASKSHEETTYPEDTL_Core);
            //@@ ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {

            _oldTaskSheetTypeLstResult = new GetTaskSheetTypeLstResult();
            LoadData();
            //LoadParentCode();

            base.Preload();
        }


        private void LoadParentCode(string pDept) {
            IsBusy = true;
            try {
                ObservableCollection<Option> _taskSheetTypeLst = new ObservableCollection<Option>();
                GetTaskSheetTypeLstRt _rt = new GetTaskSheetTypeLstRt() {
                    pDepartmentCode = pDept,
                    pParentCode = "",
                    pStatus = ' ',
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = 1,
                    bPageSize = 999,
                    bIp = LoginInfo.wCurrentIp
                };
                GetTaskSheetTypeLstRp _u = _repository.GetTaskSheetTypeLst(_rt);
                ObservableCollection<Option> _taskSheetTypeList = new ObservableCollection<Option>();
                _taskSheetTypeList.Add(new Option { Title = string.Empty, Key = "" });
                if (_u != null && _u.wRecordCount > 0) {
                    //排除与副类型相同的类型（一个类型不能同时是母类型和副类型）
                    foreach (GetTaskSheetTypeLstResult result in _u.wLst.Where(item => item.wCode != TaskSheetTypeResult.wCode))
                        _taskSheetTypeList.Add(new Option { Title = result.wTitle, Key = result.wCode });
                }
                ParentCodeLst = _taskSheetTypeList;
                //LoadCode();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        //private void LoadCode() {
        //    IsBusy = true;
        //    try {
        //        ObservableCollection<Option> _taskSheetTypeLst = new ObservableCollection<Option>();
        //        GetTaskSheetTypeLstRt _rt = new GetTaskSheetTypeLstRt() {
        //            pDepartmentCode = "",
        //            pParentCode = wParentCode,
        //            pStatus = ' ',
        //            bLangCd = LoginInfo.wUsrSysLang,
        //            bPageNum = 1,
        //            bPageSize = 999
        //        };
        //        GetTaskSheetTypeLstRp _u = _repository.GetTaskSheetTypeLst(_rt);
        //        ObservableCollection<Option> _taskSheetTypeList = new ObservableCollection<Option>();
        //        _taskSheetTypeList.Add(new Option { Title = string.Empty, Key = "" });
        //        if (_u != null && _u.wRecordCount > 0) {
        //            foreach (GetTaskSheetTypeLstResult result in _u.wLst)
        //                _taskSheetTypeList.Add(new Option { Title = result.wTitle, Key = result.wCode });
        //        }
        //        CodeLst = _taskSheetTypeList;
        //    } catch (Exception ex) {
        //        ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
        //    } finally {
        //        IsBusy = false;
        //    }
        //}
        private GetTaskSheetTypeResult _TaskSheetTypeResult = new GetTaskSheetTypeResult();
        public GetTaskSheetTypeResult TaskSheetTypeResult {
            get {

                return _TaskSheetTypeResult;


            }
            set {
                Set(() => TaskSheetTypeResult, ref _TaskSheetTypeResult, value);
            }
        }

        private void _TaskSheetTypeResult_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wDepartmentCode":
                    LoadParentCode(_TaskSheetTypeResult.wDepartmentCode);
                    break;
                default:
                    break;
            }
        }

        //Command Function
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(TaskSheetTypeResult.wCode) || string.IsNullOrEmpty(TaskSheetTypeResult.wDepartmentCode)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            if (ParamIn.bActionType == ActionType.UPDATE) {
                if (!string.IsNullOrWhiteSpace(TaskSheetTypeResult.wParentCode)) {
                    GetTaskSheetTypeLstRt _rt = new GetTaskSheetTypeLstRt() {
                        pDepartmentCode = _oldTaskSheetTypeLstResult.wDepartmentCode,
                        pParentCode = _oldTaskSheetTypeLstResult.wCode,
                        pStatus = ' ',
                        bLangCd = LoginInfo.wUsrSysLang,
                        bPageNum = 1,
                        bPageSize = 999,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetTaskSheetTypeLstRp _u = _repository.GetTaskSheetTypeLst(_rt);
                    if (_u != null && _u.wRecordCount > 0) {
                        ShowMessage(DialogType.Caution, Lang.global_msgItemExist);
                        return false;
                    }
                }
            }
            if (string.IsNullOrWhiteSpace(TaskSheetTypeResult.wParentCode)) {
                TaskSheetTypeResult.wParentCode = "";
            }
            if (TaskSheetTypeResult.wStatus == default(char)) {
                TaskSheetTypeResult.wStatus = 'A';
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }


        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareTaskSheetTypeData();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }

        #region Function
        private bool CompareTaskSheetTypeData() {
            if (TaskSheetTypeResult.wCode != _oldTaskSheetTypeLstResult.wCode)
                return true;
            else if (TaskSheetTypeResult.wDepartmentCode != _oldTaskSheetTypeLstResult.wDepartmentCode)
                return true;
            if (TaskSheetTypeResult.wStatus != _oldTaskSheetTypeLstResult.wStatus)
                return true;
            if (TaskSheetTypeResult.wTitle != _oldTaskSheetTypeLstResult.wTitle)
                return true;
            if (TaskSheetTypeResult.wParentCode != _oldTaskSheetTypeLstResult.wParentCode)
                return true;

            return false;
        }
        private void LoadData() {
            this.wIsEnabled = ParamIn.bActionType != ActionType.UPDATE;

            GetTaskSheetTypeRt rt = new GetTaskSheetTypeRt() { bIp = LoginInfo.wCurrentIp };
            if (ParamIn.bActionType == ActionType.UPDATE) {
                GetTaskSheetTypeLstResult _taskSheetTypeLstResult = ParamIn.bData as GetTaskSheetTypeLstResult;
                _oldTaskSheetTypeLstResult = ParamIn.bData as GetTaskSheetTypeLstResult;

                if (_taskSheetTypeLstResult != null) {
                    GetTaskSheetTypeRt _rt = new GetTaskSheetTypeRt {
                        pDepartmentCode = _taskSheetTypeLstResult.wDepartmentCode,
                        pCode = _taskSheetTypeLstResult.wCode,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetTaskSheetTypeRp _u = _repository.GetTaskSheetType(_rt);
                    if (_u.msg == "OK") {
                        TaskSheetTypeResult = _u.wLst.Count() == 1 ? _u.wLst[0] : new GetTaskSheetTypeResult();
                        if (TaskSheetTypeResult.wStatus == 'T') {
                            IsActive = false;
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    }
                }

            } else {

                TaskSheetTypeResult = new GetTaskSheetTypeResult();
                TaskSheetTypeResult.wCrtDt = DateTime.UtcNow.AddHours(8);
                TaskSheetTypeResult.wDepartmentCode = LoginInfo.wDept;
                TaskSheetTypeResult.wStatus = 'A';

                _oldTaskSheetTypeLstResult.wDepartmentCode = LoginInfo.wDept;
                _oldTaskSheetTypeLstResult.wStatus = TaskSheetTypeResult.wStatus;
            }
            _TaskSheetTypeResult.PropertyChanged += _TaskSheetTypeResult_PropertyChanged;
            LoadParentCode(TaskSheetTypeResult.wDepartmentCode);
        }

        private async void SaveData() {

            if (ParamIn.bActionType == ActionType.INSERT) {
                TaskSheetTypeResult.wCrtDt = RollsMary.Share.Utils.Now;
                TaskSheetTypeResult.wUpdBy = base.UpdateUserRid ?? 0;
            }
            TaskSheetTypeResult.wUpdBy = base.UpdateUserRid ?? 0;
            TaskSheetTypeResult.wUpdDt = DateTime.UtcNow.AddHours(8);

            SetTaskSheetTypeResult _setTaskSheetTypeResult = new SetTaskSheetTypeResult {
                wDepartmentCode = TaskSheetTypeResult.wDepartmentCode,
                wCode = TaskSheetTypeResult.wCode,
                wParentCode = TaskSheetTypeResult.wParentCode,
                wTitle = TaskSheetTypeResult.wTitle,
                wCrtDt = TaskSheetTypeResult.wCrtDt,
                wCrtBy = TaskSheetTypeResult.wCrtBy,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wStatus = TaskSheetTypeResult.wStatus
            };

            SetTaskSheetTypeRp _rtn = await _repository.SetTaskSheetTypeAsync(new SetTaskSheetTypeRt { bIp = LoginInfo.wCurrentIp, pLst = new SetTaskSheetTypeResult[] { _setTaskSheetTypeResult } }, ParamIn.bActionType);
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        #endregion

    }
}
