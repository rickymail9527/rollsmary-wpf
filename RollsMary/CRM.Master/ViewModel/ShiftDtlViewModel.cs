using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.Constants;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Master.ViewModel {
    class ShiftDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShiftDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region Constructor
        public ShiftDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
            ShowResultData = new GetShiftDetails_MasterResult();
        }
        #endregion

        #region private properties
        private IMasterRepository __repository;
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        private Int32? __sequenceNo;
        private GetShiftDetails_MasterResult __showResultData;
        private GetShiftDetails_MasterResult __oldshowResultData;
        private ObservableCollection<Option> __departmentLst;
        private ObservableCollection<Option> __statusLst;
        #endregion private properties

        #region Public Properties
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                }
                return __ucUpdatedbyVM;
            }
        }
        public ObservableCollection<Option> DepartmentLst {
            get { return this.__departmentLst; }
            set {
                Set(() => DepartmentLst, ref __departmentLst, value);
                RaisePropertyChanged("DepartmentLst");
            }
        }
        public GetShiftDetails_MasterResult ShowResultData {
            get { return __showResultData; }
            set {
                Set(() => ShowResultData, ref __showResultData, value);
                RaisePropertyChanged("ShowResultData");
            }
        }
        public Int32? SequenceNo {
            get { return __sequenceNo; }
            set {
                Set(() => SequenceNo, ref __sequenceNo, value);
                RaisePropertyChanged("SequenceNo");
            }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
                RaisePropertyChanged("IsActive");
            }
        }
        private Option __selectedDepartment;
        public Option SelectedDepartment {
            get {
                return __selectedDepartment;
            }
            set {
                Set(() => SelectedDepartment, ref __selectedDepartment, value);
                if (ShowResultData != null) { ShowResultData.wDepartmentCd = value != null ? value.Key : string.Empty; }
            }
        }
        private string __departmentName;
        public string DepartmentName {
            get { return __departmentName; }
            set {
                Set(() => DepartmentName, ref __departmentName, value);
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SHIFTDTL;
            ModuleTitle = "SHIFTDTL";
            TitleName = Lang.typeSHIFT_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            LoadDepartmentList();
            ShowResultData = new GetShiftDetails_MasterResult();
            __oldshowResultData = new GetShiftDetails_MasterResult();
            IsActive = true;
            ShowResultData.wStatus = (char)Status.Active;
            __oldshowResultData.wStatus = (char)Status.Active;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetShiftDetails_MasterResult _shiftDetailsResult = ParamIn.bData as GetShiftDetails_MasterResult;
                __oldshowResultData = (GetShiftDetails_MasterResult)RollsMary.Share.Utils.CloneObject(_shiftDetailsResult);
                if (_shiftDetailsResult != null) {
                    if (_shiftDetailsResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    ShowResultData.RowID = _shiftDetailsResult.RowID;
                    ShowResultData.wName = _shiftDetailsResult.wName;
                    ShowResultData.wCode = _shiftDetailsResult.wCode;
                    ShowResultData.wDepartmentCd = _shiftDetailsResult.wDepartmentCd;
                    if (DepartmentLst != null && DepartmentLst.Count > 0 && ShowResultData.wDepartmentCd != null) {
                        SelectedDepartment = DepartmentLst.Where(obj => obj.Key == ShowResultData.wDepartmentCd).FirstOrDefault();
                    }
                    ShowResultData.wSeqNo = _shiftDetailsResult.wSeqNo;
                    ShowResultData.wStatus = _shiftDetailsResult.wStatus;
                    SequenceNo = _shiftDetailsResult.wSeqNo;
                    UcUpdatedbyVM.wUpdByCName = _shiftDetailsResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _shiftDetailsResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _shiftDetailsResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _shiftDetailsResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ShowResultData.wStatus = (char)Status.Active;
                ObservableCollection<GetRoute_MasterResult> record = ParamIn.bData as ObservableCollection<GetRoute_MasterResult>;
                if (record != null && record.Count > 0) {
                    ShowResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;
                    SequenceNo = record.Max(obj => obj.wSeqNo) + 1;
                } else {
                    ShowResultData.wSeqNo = 1;
                    SequenceNo = 1;
                }
                UcUpdatedbyVM.IsShow = false;
            }
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(ShowResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(ShowResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            base.Preload();
        }


        #endregion

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ShowResultData = new GetShiftDetails_MasterResult();
            }
            base.Run_ResetCommand();
        }
        #endregion

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareShiftSetting();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        private bool CompareShiftSetting() {
            if (__oldshowResultData.RowID != ShowResultData.RowID)
                return true;
            else if (__oldshowResultData.wCode != ShowResultData.wCode)
                return true;
            else if (__oldshowResultData.wDepartmentCd != ShowResultData.wDepartmentCd)
                return true;
            else if (__oldshowResultData.wName != ShowResultData.wName)
                return true;
            else if (__oldshowResultData.wStatus != ShowResultData.wStatus)
                return true;
            return false;
        }

        #region SaveCommand
        public override bool Before_SaveCommand() {
            //部門
            if (SelectedDepartment == null) {
                if (!string.IsNullOrWhiteSpace(DepartmentName) && DepartmentLst != null && DepartmentLst.Count > 0) {
                    if (DepartmentLst.Where(obj => obj.Title == DepartmentName).ToList().Count == 0) {
                        DepartmentName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wDepartment)));
                        return false;
                    } else {
                        SelectedDepartment = DepartmentLst.Where(dl => dl.Title == DepartmentName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(DepartmentName) && (DepartmentLst == null || DepartmentLst.Count == 0)) {
                    DepartmentName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wDepartment)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(ShowResultData.wDepartmentCd)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wShift, " " + Lang.msgDepartmentError)));
                return false;
            } else if (string.IsNullOrEmpty(ShowResultData.wName) || ShowResultData.wName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShift, " " + Lang.wShiftPeriod)));
                return false;
            } else if (SequenceNo == null || SequenceNo.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShift, " " + Lang.wSeqNo)));
                return false;
            } else if (string.IsNullOrEmpty(ShowResultData.wSeqNo.ToString())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShift, " " + Lang.wSeqNo)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                List<SetShiftDetailsResult> list = new List<SetShiftDetailsResult>();
                list.Add(
                     new SetShiftDetailsResult {
                         RowID = ShowResultData.RowID,
                         wName = ShowResultData.wName,
                         wCode = String.IsNullOrEmpty(ShowResultData.wCode) ? " " : ShowResultData.wCode,
                         wDepartmentCd = ShowResultData.wDepartmentCd,
                         wSeqNo = (int)SequenceNo,
                         wStatus = ShowResultData.wStatus,
                         wCrtBy = base.UpdateUserRid ?? 0,
                         wCrtDt = DateTime.Now,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = DateTime.Now,
                     });
                SetShiftDetailsRt rt = new SetShiftDetailsRt();
                SetShiftDetailsRp rp = new SetShiftDetailsRp();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                rp = __repository.SetShiftDetails(rt, ParamIn.bActionType);

                if (!rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wShift, ParamIn.bActionType.ToString(), rp?.msg));
                } else {
                    ShowMessage(DialogType.Information, string.Format("{0} - {1}", ParamIn.bActionType.ToString(), Lang.global_msgSuccess));
                    Run_CloseCommand();
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wShift, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region Private Function
        private void LoadDepartmentList() {
            DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
            StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
        }
        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetShiftDetails_MasterResult result = __oldshowResultData;
                List<SetShiftDetailsResult> list = new List<SetShiftDetailsResult>();
                list.Add(
                    new SetShiftDetailsResult {
                        RowID = result.RowID,
                        wStatus = 'A',
                        wCrtDt = result.wCrtDt,
                        wUpdDt = DateTime.Now,
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetShiftDetailsRt rt = new SetShiftDetailsRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetShiftDetailsRp _rp = __repository.SetShiftDetails(rt, ActionType.DELETE);
                if (_rp.msg.Equals("OK")) {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Shift Delete", ex.Message));
            }

        }
        #endregion
    }
}
