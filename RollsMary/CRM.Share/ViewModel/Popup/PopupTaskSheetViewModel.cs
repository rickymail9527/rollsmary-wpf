using CRM.Share.ShareService;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows;

namespace CRM.Share.ViewModel.Popup {

    public class PopupTaskSheetViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupTaskSheetViewModel>(TypeKey);
            /**************************************************************/
        }

        public Service.ShareRepository __repository = new Service.ShareRepository();
        protected RelayCommand __SubmitCommand;
        protected RelayCommand __CancelCommand;

        #region Data

        private GetTaskSheetResult __TaskSheetResultData = new GetTaskSheetResult();

        public GetTaskSheetResult TaskSheetResultData {
            get { return __TaskSheetResultData; }
            set {
                Set(() => TaskSheetResultData, ref __TaskSheetResultData, value);
            }
        }

        #endregion Data

        #region override functions

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CRM_TASKSHEETDTL;
            ModuleTitle = Lang.typeCRM_TASKSHEETDTL_Core;
            TitleName = Lang.typeCRM_TASKSHEETDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Default value
            TaskSheetResultData = new GetTaskSheetResult();
            TaskSheetResultData.wCompNo = LoginInfo.wCompNo;
            TaskSheetResultData.wDeptCd = LoginInfo.wDept;
            TaskSheetResultData.wDate = DateTime.UtcNow.AddHours(8);
            TaskSheetResultData.wStatus = 'A';
            TaskSheetResultData.wRelatedRid = ((GetTaskSheetResult)ParamIn.bData).wRelatedRid;
            TaskSheetResultData.wRelatedType = ((GetTaskSheetResult)ParamIn.bData).wRelatedType;
            TaskSheetResultData.wContent = ((GetTaskSheetResult)ParamIn.bData).wContent;
            TaskSheetResultData.wRemark = ((GetTaskSheetResult)ParamIn.bData).wRemark;
            TaskSheetResultData.wTaskType = ((GetTaskSheetResult)ParamIn.bData).wTaskType;
            TaskSheetResultData.wSubTaskType = ((GetTaskSheetResult)ParamIn.bData).wSubTaskType;
            base.Preload();
        }

        private void SetTaskSheet() {
            if (string.IsNullOrWhiteSpace(TaskSheetResultData.wRelateAgentCodeIn)) {
                TaskSheetResultData.wRelateAgentCodeIn = "";
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResultData.wRelatedType)) {
                TaskSheetResultData.wRelatedType = "";
            }
            if (TaskSheetResultData.wRelatedRid == null) {
                TaskSheetResultData.wRelatedRid = 0;
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResultData.wTaskType)) {
                TaskSheetResultData.wTaskType = "";
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResultData.wSubTaskType)) {
                TaskSheetResultData.wSubTaskType = "";
            }
            if (TaskSheetResultData.wIsInhouse == default(char)) {
                TaskSheetResultData.wIsInhouse = 'N';
            }
            if (TaskSheetResultData.wHasDoc == default(char)) {
                TaskSheetResultData.wHasDoc = 'N';
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResultData.wContent)) {
                TaskSheetResultData.wContent = "";
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResultData.wRemark)) {
                TaskSheetResultData.wRemark = "";
            }
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Corp Event Agent Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        #endregion override functions

        #region RelayCommand

        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(() => SaveCommand())
                       );
            }
        }

        private void SaveCommand() {
            MessageBoxResult dialogResult = MessageBox.Show(Lang.msgConfirmSave, "", MessageBoxButton.OKCancel);
            if ((MessageBoxResult.OK == dialogResult)) {
                SetTaskSheet();
                if (base.Before_SaveCommand()) {
                    Check_ActionCodeProcess("UPDATE", new ModelBase() { bData = TaskSheetResultData, bActionType = ActionType.INSERT }, this.FunctionCd);
                    if (base.UpdateUserRid > 0)
                        if (SaveResults()) {
                            Close(PopupResultType.Success);
                        }
                }
            }
        }

        public RelayCommand CancelCommand {
            get { return __CancelCommand ?? (__CancelCommand = new RelayCommand(() => Close(PopupResultType.Cancel))); }
        }

        public virtual void Close(PopupResultType pResult) {
            Cleanup();
            Run_CloseCommand(pResult);
        }

        #endregion RelayCommand

        #region Private functions

        private bool SaveResults() {
            try {
                TaskSheetResultData.wUpdBy = base.UpdateUserRid ?? 0;
                TaskSheetResultData.wUpdDt = DateTime.UtcNow.AddHours(8);

                if (ParamIn.bActionType == ActionType.INSERT) {
                    TaskSheetResultData.wCounterRid = LoginInfo.wServiceCounterRid;

                    TaskSheetResultData.wHasDoc = 'N';
                    TaskSheetResultData.wCrtBy = base.UpdateUserRid ?? 0;
                    TaskSheetResultData.wFollowUpBy = base.UpdateUserRid ?? 0;
                    TaskSheetResultData.wFollowUpDt = DateTime.UtcNow.AddHours(8);
                    TaskSheetResultData.wDeptCd = LoginInfo.wDept;
                }

                SetTaskSheet_ShareRt _rt = new SetTaskSheet_ShareRt();
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                GetTaskSheetResult[] _lst = new GetTaskSheetResult[1];

                _lst[0] = TaskSheetResultData;
                _rt.pData = _lst;
                SetTaskSheet_ShareRp _rp = __repository.SetTaskSheet(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Task Sheet Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        TaskSheetResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        ParamIn.bData = TaskSheetResultData;
                        //if (ParamIn.bActionType == ActionType.INSERT)
                        //    LoadTaskSheet(_rp.wLst.FirstOrDefault().RowID);
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Task Sheet Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }

        #endregion Private functions
    }
}