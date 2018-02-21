using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Global.Constants;
using CRM.Share.ViewModel;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;


namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class RoomAllotmentNameDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomAllotmentNameDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMasterRepository __repository;
        private GetRoomAllotment_MasterResult _oldRoomAllotmentResult;
        #endregion private properties

        private GetRoomAllotment_MasterResult __RoomAllotmentResultData;
        public GetRoomAllotment_MasterResult RoomAllotmentResultData {
            get { return __RoomAllotmentResultData; }
            set {
                Set(() => RoomAllotmentResultData, ref __RoomAllotmentResultData, value);
                RaisePropertyChanged("RoomAllotmentResultData");
            }
        }

        private ObservableCollection<SetServiceCounterAllotmentResult> __ServiceCounterResultData;
        public ObservableCollection<SetServiceCounterAllotmentResult> ServiceCounterResultData {
            get { return __ServiceCounterResultData; }
            set {
                Set(() => ServiceCounterResultData, ref __ServiceCounterResultData, value);
                RaisePropertyChanged("ServiceCounterResultData");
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

        private Int32? __sequenceNo;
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

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }
        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get {
                if (__departmentLst == null) {
                    __departmentLst = Helper.OptionLst.RoomAllotmentNameDeptLst.Get();
                }

                return __departmentLst;
            }
        }
        public RoomAllotmentNameDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMALLOTMENTNAMEDTL;
            ModuleTitle = "ROOMALLOTMENTNAMEDTL";
            TitleName = Lang.typeROOMALLOTMENTNAMEDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            RoomAllotmentResultData = new GetRoomAllotment_MasterResult();
            _oldRoomAllotmentResult = new GetRoomAllotment_MasterResult();
            IsActive = true;
            RoomAllotmentResultData.wStatus = (char)Status.Active;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetRoomAllotment_MasterResult _roomAllotmentResult = ParamIn.bData as GetRoomAllotment_MasterResult;
                _oldRoomAllotmentResult = ParamIn.bData as GetRoomAllotment_MasterResult;
                if (_roomAllotmentResult != null) {
                    if (_roomAllotmentResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    RoomAllotmentResultData.RowID = _roomAllotmentResult.RowID;
                    RoomAllotmentResultData.wName = _roomAllotmentResult.wName;
                    RoomAllotmentResultData.wCode = _roomAllotmentResult.wCode;
                    RoomAllotmentResultData.wRemarks = _roomAllotmentResult.wRemarks;
                    RoomAllotmentResultData.wSeqNo = _roomAllotmentResult.wSeqNo;
                    SequenceNo = _roomAllotmentResult.wSeqNo;
                    RoomAllotmentResultData.wStatus = _roomAllotmentResult.wStatus;
                    RoomAllotmentResultData.wDept = _roomAllotmentResult.wDept;
                    UcUpdatedbyVM.wUpdByCName = _roomAllotmentResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _roomAllotmentResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _roomAllotmentResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _roomAllotmentResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                    LoadServiceCounterData(_roomAllotmentResult.RowID);
                    Set_CommandEnable(CommandLst.ResetCommand, false);
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ObservableCollection<GetRoomAllotment_MasterResult> record = ParamIn.bData as ObservableCollection<GetRoomAllotment_MasterResult>;
                if (record != null && record.Count > 0) {
                    RoomAllotmentResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                    SequenceNo = record.Max(obj => obj.wSeqNo) + 1;
                } else {
                    RoomAllotmentResultData.wSeqNo = 1;
                    SequenceNo = 1;
                }
                RoomAllotmentResultData.wStatus = 'A';
                _oldRoomAllotmentResult.wSeqNo = RoomAllotmentResultData.wSeqNo;
                _oldRoomAllotmentResult.wStatus = RoomAllotmentResultData.wStatus;
            }

            RoomAllotmentResultData.wCrtDt = DateTime.Now;
            StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(RoomAllotmentResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(RoomAllotmentResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));

            base.Preload();
        }

        private bool CompareRoomAllotment() {
            if (_oldRoomAllotmentResult.wCode != RoomAllotmentResultData.wCode)
                return true;
            else if (_oldRoomAllotmentResult.wName != RoomAllotmentResultData.wName)
                return true;
            else if (_oldRoomAllotmentResult.wRemarks != RoomAllotmentResultData.wRemarks)
                return true;
            else if (_oldRoomAllotmentResult.wRoomRid != RoomAllotmentResultData.wRoomRid)
                return true;
            else if (_oldRoomAllotmentResult.wStatus != RoomAllotmentResultData.wStatus)
                return true;
            else if (_oldRoomAllotmentResult.wSeqNo != SequenceNo)
                return true;
            else if (_oldRoomAllotmentResult.wDept != RoomAllotmentResultData.wDept)
                return true;

            return false;
        }

        #region Command

        #region Add Command
        private ICommand __addAllotmentCmd;
        public ICommand AddAllotmentCmd {
            get {
                if (__addAllotmentCmd == null) {
                    __addAllotmentCmd = new RelayCommand(() => AddRoomAllotmentServiceCounter());
                }
                return __addAllotmentCmd;
            }
        }
        #endregion

        #region ResetCommand
        public override void Run_ResetCommand() {
            RoomAllotmentResultData = new GetRoomAllotment_MasterResult();
            LoadServiceCounterData((ParamIn.bData as GetRoomAllotment_MasterResult).RowID);
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {

            if (string.IsNullOrEmpty(RoomAllotmentResultData.wName) || RoomAllotmentResultData.wName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoomAllotment, " " + Lang.wName)));
                return false;
            } else if (string.IsNullOrEmpty(RoomAllotmentResultData.wCode) || RoomAllotmentResultData.wCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoomAllotment, " " + Lang.wCode)));
                return false;
                //} else if (string.IsNullOrEmpty(RoomAllotmentResultData.wRemarks) || RoomAllotmentResultData.wRemarks.Trim() == "") {
                //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoomAllotment, " " + Lang.wRemark)));
                //    return false;
            } else if (string.IsNullOrEmpty(RoomAllotmentResultData.wSeqNo.ToString())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoomAllotment, " " + Lang.wSeqNo)));
                return false;
            }
            GetRoomAllotmentRt _getRoomAllotmentRt = new GetRoomAllotmentRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            };
            GetRoomAllotmentRp roomAllotmentmentLst = __repository.GetRoomAllotment(_getRoomAllotmentRt);
            if (roomAllotmentmentLst.wLst != null && roomAllotmentmentLst.wLst.Any(r => r.wCode == RoomAllotmentResultData.wCode && r.wName == RoomAllotmentResultData.wName && r.RowID != RoomAllotmentResultData.RowID && r.wStatus != 'T')) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoRoomAllotmentAlreadyExists));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {

                if (RoomAllotmentResultData.wRemarks == null)
                    RoomAllotmentResultData.wRemarks = "";

                ActionRoomAllotSubRt actionResult = new ActionRoomAllotSubRt();
                actionResult.pRoomAllotmentResult = new SetRoomAllotmentResult() {
                    RowID = RoomAllotmentResultData.RowID,
                    wCode = RoomAllotmentResultData.wCode,
                    wRemark = RoomAllotmentResultData.wRemarks,
                    wName = RoomAllotmentResultData.wName,
                    wSeqNo = RoomAllotmentResultData.wSeqNo,
                    wStatus = RoomAllotmentResultData.wStatus,//'A',
                    wCrtDt = DateTime.Now,
                    wCrtBy = base.UpdateUserRid ?? 0,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now,
                    wDept = RoomAllotmentResultData.wDept
                };

                // if (ParamIn.bActionType == ActionType.INSERT)
                if (ServiceCounterResultData != null)
                    actionResult.pServiceCounterAllotmentResult = ServiceCounterResultData.ToArray();

                ActionRoomAllotRt _rt = new ActionRoomAllotRt();
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pResult = actionResult;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;

                ActionRoomAllotRp _rp = __repository.ActionRoomAllotment(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Room Allotment Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    if (ParamIn.bActionType == ActionType.INSERT && _rp.pRoomAllotmentNameRid != null && _rp.pRoomAllotmentNameRid > 0) {
                        RoomAllotmentResultData.RowID = (long)_rp.pRoomAllotmentNameRid;
                    }
                    ParamIn.bActionType = ActionType.UPDATE;
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    _oldRoomAllotmentResult = RoomAllotmentResultData;
                    IsError = true;
                    IsDirty = false;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Room Allotment  ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareRoomAllotment();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        #region Remove Service Counter Allotment
        private ICommand __removeStrCounterAllotment;
        public ICommand RemoveStrCounterAllotment {
            get {
                if (__removeStrCounterAllotment == null)
                    __removeStrCounterAllotment = new RelayCommand<object>((param) => RemoveStrCounterAllot(param));
                return __removeStrCounterAllotment;
            }
        }

        private void RemoveStrCounterAllot(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ROOMALLOTMENTNAMEDTL");
            }
        }

        private void OnDeleteData(SetServiceCounterAllotmentResult pRecord) {
            ServiceCounterResultData.Remove(pRecord);
            IsDirty = true;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as SetServiceCounterAllotmentResult);
        }
        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetRoomAllotment_MasterResult result = _oldRoomAllotmentResult;

                ActionRoomAllotSubRt actionResult = new ActionRoomAllotSubRt();
                actionResult.pRoomAllotmentResult = new SetRoomAllotmentResult();
                actionResult.pRoomAllotmentResult.RowID = result.RowID;
                actionResult.pRoomAllotmentResult.wCode = result.wCode;
                actionResult.pRoomAllotmentResult.wRemark = result.wRemarks;
                actionResult.pRoomAllotmentResult.wName = result.wName;
                actionResult.pRoomAllotmentResult.wSeqNo = result.wSeqNo;
                actionResult.pRoomAllotmentResult.wStatus = 'A';
                actionResult.pRoomAllotmentResult.wCrtDt = DateTime.Now;
                actionResult.pRoomAllotmentResult.wCrtBy = base.UpdateUserRid ?? 0;
                actionResult.pRoomAllotmentResult.wUpdBy = base.UpdateUserRid ?? 0;
                actionResult.pRoomAllotmentResult.wUpdDt = DateTime.Now;
                actionResult.pServiceCounterAllotmentResult = (new List<SetServiceCounterAllotmentResult>()).ToArray();
                ParamIn.bActionType = ActionType.DELETE;

                ActionRoomAllotRt _rt = new ActionRoomAllotRt();
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pResult = actionResult;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;

                ActionRoomAllotRp _rp = __repository.ActionRoomAllotment(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Room Allotment Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "RoomAllotment Delete", ex.Message));
            }

        }
        #endregion
        #endregion

        #region Function

        private void AddRoomAllotmentServiceCounter() {
            if (RoomAllotmentResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveRoomAllotmentFirst);
            } else {
                ModelBase _param = new ModelBase() { bData = ServiceCounterResultData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.SERVICECOUNTERCONTACTDTL };
                bool isNew = CreatePopup(typeof(RoomAllotmentStrCounterDtlView), "", _param);
                if (isNew)
                    IsDirty = true;
            }
        }

        private async void LoadServiceCounterData(long lpRoomAllotmentNameRid) {

            IsBusy = true;
            try {
                GetRoomAllotmentServiceCounterRp _u = await __repository.GetRoomAllotmentServiceCounterAsync(new GetRoomAllotmentServiceCounterRt {
                    pRoomAllotmentNameRid = lpRoomAllotmentNameRid,
                    bIp = LoginInfo.wCurrentIp
                });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    ObservableCollection<GetRoomAllotmentServiceCounterResult> _roomAllotmentServiceCounterResultData = new ObservableCollection<GetRoomAllotmentServiceCounterResult>(_u.wLst);

                    ServiceCounterResultData = new ObservableCollection<SetServiceCounterAllotmentResult>();
                    SetServiceCounterAllotmentResult rt;

                    if (_roomAllotmentServiceCounterResultData != null && _roomAllotmentServiceCounterResultData.Count > 0) {
                        foreach (GetRoomAllotmentServiceCounterResult item in _roomAllotmentServiceCounterResultData) {
                            rt = new SetServiceCounterAllotmentResult();
                            rt.RowID = item.RowID;
                            rt.wCode = item.wCode;
                            rt.wCounterRid = item.wCounterRid;
                            rt.wName = item.wName;
                            if (item.wSmsRoomID != null) {
                                rt.wSmsRoomID = (int)item.wSmsRoomID;
                            }
                            if (item.wRollexCompNo != null) {
                                rt.wRollexCompNo = (int)item.wRollexCompNo;
                            }
                            rt.wRegion = item.wRegion;
                            rt.wDefaultHotelCode = item.wDefaultHotelCode;
                            rt.wCurrCode = item.wCurrCode;
                            rt.wRemark = item.wRemark;
                            rt.wStatus = 'A';
                            rt.wCrtDt = item.wCrtDt;
                            rt.wCrtBy = item.wCrtBy;
                            rt.wUpdBy = item.wUpdBy;
                            rt.wUpdDt = item.wUpdDt;

                            ServiceCounterResultData.Add(rt);
                        }
                    }

                } else {
                    ServiceCounterResultData = new ObservableCollection<SetServiceCounterAllotmentResult>();
                    ShowMessage(DialogType.Information, string.Format("{1} - {0}", Lang.wRoomAllotmentServiceCounter, Lang.global_msgNoRecord));
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtn != null) {

                if (string.Equals(pFunctionCd, "ROOMALLOTMENTSERVICECOUNTERDTL")) {
                    AddAllotmentDtlData(pRtn);
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private void AddAllotmentDtlData(ModelBase pRtn) {

            List<SetServiceCounterAllotmentResult> result = pRtn.bData as List<SetServiceCounterAllotmentResult>;

            if (ServiceCounterResultData == null)
                ServiceCounterResultData = new ObservableCollection<SetServiceCounterAllotmentResult>();

            if (result != null && ServiceCounterResultData != null) {
                foreach (var item in result) {
                    ServiceCounterResultData.Add(item);
                }
            }
        }


        #endregion
    }
}