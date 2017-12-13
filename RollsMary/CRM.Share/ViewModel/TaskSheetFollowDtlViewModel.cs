using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;

namespace CRM.Share.ViewModel {
    public class TaskSheetFollowDtlViewModel : ViewModelBase, INotifyPropertyChanged {
        //Cleanup Action
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TaskSheetDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IShareRepository __repository;
        #endregion

        public TaskSheetFollowDtlViewModel(IShareRepository pRepository) {
            __repository = pRepository;
        }

        #region override functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SERVICE_COUNTER_RELATIVETOLOGDTBOOK;
            ModuleTitle = "CRM_TASKSHEETFOLLOW";
            TitleName = Lang.typeCRM_TASKSHEETFOLLOW_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {
            LoadDepartment();
            LoadStatus();
            IsActive = true;
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                TaskSheetUsrData = ParamIn.bData as GetTaskSheetUsrLstResult;
                TaskSheetUsrData.wStatus = 'A';
                if (FollowDeptCdLst != null && FollowDeptCdLst.Count > 0 && LoginInfo.wDept != null) {
                    SelectedDeptCd = FollowDeptCdLst.Where(obj => obj.Key == LoginInfo.wDept).FirstOrDefault();
                }
                SelectedStatus = 'A';
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                TaskSheetUsrData = ParamIn.bData as GetTaskSheetUsrLstResult;
                if (FollowDeptCdLst != null && FollowDeptCdLst.Count > 0 && TaskSheetUsrData.wDeptCd != null) {
                    SelectedDeptCd = FollowDeptCdLst.Where(obj => obj.Key == TaskSheetUsrData.wDeptCd).FirstOrDefault();
                }
                SelectedStatus = TaskSheetUsrData.wStatus;
                IsActive = TaskSheetUsrData.wStatus == 'T' ? false : true;
            }
            UcUserVM_FollowBy.SetUsrData(TaskSheetUsrData.wUsrRid);
        }
        #endregion
        #region Data

        private bool __isActive = true;
        public bool IsActive {
            get { return this.__isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }

        private GetTaskSheetUsrLstResult __taskSheetUsrData = new GetTaskSheetUsrLstResult();
        public GetTaskSheetUsrLstResult TaskSheetUsrData {
            get { return __taskSheetUsrData; }
            set {
                Set(() => TaskSheetUsrData, ref __taskSheetUsrData, value);
            }
        }
        private ObservableCollection<Option> __StatusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__StatusLst; }
            set {
                Set(() => StatusLst, ref __StatusLst, value);
            }
        }
        private char _SelectedStatus;
        public char SelectedStatus {
            get { return this._SelectedStatus; }
            set {
                Set(() => SelectedStatus, ref _SelectedStatus, value);
            }
        }
        private void LoadStatus() {
            //IsBusy = true;
            try {

                ObservableCollection<Option> statusList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = statusList;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }
        #endregion
        #region Command
        public override bool Before_SaveCommand() {
            return true;
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = false;
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    isNoError = AddTaskSheetUsr();
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    isNoError = EditTaskSheetUsr();
                }
                if (isNoError) {
                    Run_CloseCommand(true);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Corp Event Agent Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        public bool AddTaskSheetUsr() {
            try {

                var result = __repository.SetTaskSheetUsr(new SetTaskSheetUsr_ShareRt() {
                    pData = new[] { new GetTaskSheetUsrLstResult {
                        wTaskSheetRid=TaskSheetUsrData.wTaskSheetRid,
                        wUsrRid=UcUserVM_FollowBy.wUsrRid??0,
                        wStatus=SelectedStatus,
                        wDeptCd=TaskSheetUsrData.wDeptCd,
                        wRemark=TaskSheetUsrData.wRemark,
                        wCrtBy=base.UpdateUserRid ?? 0,
                        wUpdBy=base.UpdateUserRid ?? 0
                    }},
                    bActionType = 'I',
                    bMainCompNo = LoginInfo.wCompMainNo
                }, ActionType.INSERT);
                if (!result.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter Log Add Failed", ParamIn.bActionType.ToString(), result.msg));
                    return false;
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter Log Add Failed", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            return true;
        }

        public bool EditTaskSheetUsr() {
            try {
                var result = __repository.SetTaskSheetUsr(new SetTaskSheetUsr_ShareRt() {
                    pData = new[] { new GetTaskSheetUsrLstResult {
                        RowID=TaskSheetUsrData.RowID,
                        wUsrRid=UcUserVM_FollowBy.wUsrRid??0,
                        wStatus=SelectedStatus,
                        wDeptCd=TaskSheetUsrData.wDeptCd,
                        wRemark=TaskSheetUsrData.wRemark,
                        wUpdBy=base.UpdateUserRid ?? 0
                    }},
                    bActionType = 'U',
                    bMainCompNo = LoginInfo.wCompMainNo
                }, ActionType.UPDATE);
                if (!result.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter Log Add Failed", ParamIn.bActionType.ToString(), result.msg));
                    return false;
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter Log Add Failed", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            return true;
        }

        #endregion

        #region  Follow Staff
        private UcUserViewModel __ucUserVM_FollowBy;

        public UcUserViewModel UcUserVM_FollowBy {
            get {
                if (__ucUserVM_FollowBy == null) {
                    __ucUserVM_FollowBy = new UcUserViewModel();
                    __ucUserVM_FollowBy.PropertyChanged += __ucUserVM_FollowBy_PropertyChanged;
                }
                return __ucUserVM_FollowBy;
            }
        }

        private ObservableCollection<Option> __FollowDeptCdLst;
        public ObservableCollection<Option> FollowDeptCdLst {
            get { return this.__FollowDeptCdLst; }
            set {
                Set(() => FollowDeptCdLst, ref __FollowDeptCdLst, value);
                RaisePropertyChanged("FollowDeptCdLst");
            }
        }

        private string _SelectedFollowDeptCd;
        public string SelectedFollowDeptCd {
            get { return this._SelectedFollowDeptCd; }
            set {
                Set(() => SelectedFollowDeptCd, ref _SelectedFollowDeptCd, value);
            }
        }

        void __ucUserVM_FollowBy_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wDeptCd") {
                if (FollowDeptCdLst != null) {
                    var _q = FollowDeptCdLst.Where(q => q.Key == __ucUserVM_FollowBy.wDeptCd);
                    if (_q.Any()) {
                        SelectedFollowDeptCd = __ucUserVM_FollowBy.wDeptCd;
                    } else {
                        SelectedFollowDeptCd = "";
                    }
                }
            }
        }

        private Option __selectedDeptCd;

        public Option SelectedDeptCd {
            get { return this.__selectedDeptCd; }
            set {
                Set(() => SelectedDeptCd, ref __selectedDeptCd, value);
                if (TaskSheetUsrData != null) {
                    TaskSheetUsrData.wDeptCd = value != null ? value.Key : string.Empty;
                }
            }
        }

        private void LoadDepartment() {
            try {
                FollowDeptCdLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        #endregion
    }
}
