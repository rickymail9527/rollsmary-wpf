using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Global.OptionLst;
using CRM.Share.ViewModel;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    public class RoomAllotmentNameDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedByVM != null) {
                __ucUpdatedByVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomAllotmentNameDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedByVM;
        public UcUpdatedbyViewModel UcUpdatedByVM {
            get { return __ucUpdatedByVM ?? (__ucUpdatedByVM = new UcUpdatedbyViewModel { IsShow = false }); }
        }

        private GetRoomAllotmentLstResult __oldRoomAllotmentResult = new GetRoomAllotmentLstResult { wStatus = 'A' };
        private GetRoomAllotmentLstResult __roomAllotmentResult;
        public GetRoomAllotmentLstResult RoomAllotmentResult {
            get { return __roomAllotmentResult ?? (__roomAllotmentResult = new GetRoomAllotmentLstResult { wStatus = 'A' }); }
            set { Set(() => RoomAllotmentResult, ref __roomAllotmentResult, value); }
        }

        private ObservableCollection<SetServiceCounterAllotmentResult> __serviceCounterLst;
        public ObservableCollection<SetServiceCounterAllotmentResult> ServiceCounterLst {
            get { return __serviceCounterLst ?? (__serviceCounterLst = new ObservableCollection<SetServiceCounterAllotmentResult>()); }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return __departmentLst ?? (__departmentLst = RoomAllotmentNameDeptLst.Get()); }
        }

        private int? __sequenceNo;
        public int? SequenceNo {
            get { return __sequenceNo; }
            set { Set(() => SequenceNo, ref __sequenceNo, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __addServiceCounterCommand;
        public ICommand AddServiceCounterCommand {
            get { return __addServiceCounterCommand ?? (__addServiceCounterCommand = new RelayCommand(AddServiceCounter)); }
        }

        private ICommand __removeServiceCounterCommand;
        public ICommand RemoveServiceCounterCommand {
            get { return __removeServiceCounterCommand ?? (__removeServiceCounterCommand = new RelayCommand<SetServiceCounterAllotmentResult>(RemoveServiceCounter)); }
        }
        #endregion

        #region CONSTRUCTOR
        public RoomAllotmentNameDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ROOMALLOTMENTNAMEDTL;
            ModuleTitle = "ROOMALLOTMENTNAMEDTL";
            TitleName = Lang.typeROOMALLOTMENTNAMEDTL_Core;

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
            StatusLst = LookupLst.Get("COMMON_STATUS");

            if (ParamIn.bActionType == ActionType.INSERT) {
                var _lst = ParamIn.bData as ObservableCollection<GetRoomAllotmentLstResult>;
                SequenceNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;
                RoomAllotmentResult.wSeqNo = SequenceNo.GetValueOrDefault();
                __oldRoomAllotmentResult.wSeqNo = SequenceNo.GetValueOrDefault();

            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                __oldRoomAllotmentResult = ParamIn.bData as GetRoomAllotmentLstResult;

                if (__oldRoomAllotmentResult != null) {
                    RoomAllotmentResult.RowID = __oldRoomAllotmentResult.RowID;
                    RoomAllotmentResult.wName = __oldRoomAllotmentResult.wName;
                    RoomAllotmentResult.wCode = __oldRoomAllotmentResult.wCode;
                    RoomAllotmentResult.wRemarks = __oldRoomAllotmentResult.wRemarks;
                    RoomAllotmentResult.wStatus = __oldRoomAllotmentResult.wStatus;
                    RoomAllotmentResult.wDept = __oldRoomAllotmentResult.wDept;

                    UcUpdatedByVM.IsShow = true;
                    UcUpdatedByVM.wCreateDate = __oldRoomAllotmentResult.wCrtDt;
                    UcUpdatedByVM.wCreatedByCName = __oldRoomAllotmentResult.wCreatedByCName;
                    UcUpdatedByVM.wUpdDt = __oldRoomAllotmentResult.wUpdDt;
                    UcUpdatedByVM.wUpdByCName = __oldRoomAllotmentResult.wUpdByCName;

                    SequenceNo = __oldRoomAllotmentResult.wSeqNo;

                    LoadServiceCounter(__oldRoomAllotmentResult.RowID);

                    this.IsActive = __oldRoomAllotmentResult.wStatus == 'A';


                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }
        }

        private async void LoadServiceCounter(long pAllotmentGroupRID) {
            try {
                var _rt = new GetRoomAllotmentServiceCounterRt {
                    pAllotmentGroupRID = pAllotmentGroupRID,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.GetRoomAllotmentServiceCounter(_rt));

                ServiceCounterLst = new ObservableCollection<SetServiceCounterAllotmentResult>();
                ServiceCounterLst.AddRange(_rp?.wLst?.Select(item => new SetServiceCounterAllotmentResult {
                    RowID = item.RowID,
                    wCode = item.wCode,
                    wCounterRid = item.wCounterRid,
                    wName = item.wName,
                    wSmsRoomID = item.wSmsRoomID ?? 0,
                    wRollexCompNo = item.wRollexCompNo,
                    wRegion = item.wRegion,
                    wDefaultHotelCode = item.wDefaultHotelCode,
                    wCurrCode = item.wCurrCode,
                    wRemark = item.wRemark,
                    wStatus = 'A',
                    wCrtDt = item.wCrtDt,
                    wCrtBy = item.wCrtBy,
                    wUpdBy = item.wUpdBy,
                    wUpdDt = item.wUpdDt
                }));
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(RoomAllotmentResult.wName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoomAllotment, " " + Lang.wName)));
                return false;
            } else if (string.IsNullOrWhiteSpace(RoomAllotmentResult.wCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoomAllotment, " " + Lang.wCode)));
                return false;
            } else if (SequenceNo.GetValueOrDefault() <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoomAllotment, " " + Lang.wSeqNo)));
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

                    var _rt = new ActionRoomAllotmentRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pRoomAllotmentResult = new SetRoomAllotmentResult() {
                        RowID = RoomAllotmentResult.RowID,
                        wCode = RoomAllotmentResult.wCode,
                        wRemark = RoomAllotmentResult.wRemarks.IsNull(string.Empty),
                        wName = RoomAllotmentResult.wName,
                        wSeqNo = SequenceNo ?? 1,
                        wDept = RoomAllotmentResult.wDept,
                        wStatus = RoomAllotmentResult.wStatus,
                        wCrtBy = pUpdBy,
                        wCrtDt = DateTime.Now,
                        wUpdBy = pUpdBy,
                        wUpdDt = DateTime.Now
                    };
                    _rt.pServiceCounterAllotmentResult = ServiceCounterLst.Foreach(item => {
                        item.wCrtBy = pUpdBy;
                        item.wCrtDt = DateTime.Now;
                        item.wUpdBy = pUpdBy;
                        item.wUpdDt = DateTime.Now;
                    }).ToArray();

                    var _rp = await Task.Run(() => __repository.ActionRoomAllotment(_rt, ParamIn.bActionType));
                    if (_rp?.msg == "OK") {
                        ParamIn.bActionType = ActionType.UPDATE;

                        RoomAllotmentResult.RowID = _rp.wRoomAllotmentRID ?? 0;

                        __oldRoomAllotmentResult.RowID = RoomAllotmentResult.RowID;
                        __oldRoomAllotmentResult.wCode = RoomAllotmentResult.wCode;
                        __oldRoomAllotmentResult.wRemarks = RoomAllotmentResult.wRemarks;
                        __oldRoomAllotmentResult.wName = RoomAllotmentResult.wName;
                        __oldRoomAllotmentResult.wSeqNo = SequenceNo ?? 1;
                        __oldRoomAllotmentResult.wDept = RoomAllotmentResult.wDept;
                        __oldRoomAllotmentResult.wStatus = RoomAllotmentResult.wStatus;

                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    } else {
                        if (_rp != null)
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Room Allotment", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Room Allotment  ", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }

                base.Run_SaveCommand();
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareRoomAllotmentDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtn != null) {
                if (string.Equals(pFunctionCd, "ROOMALLOTMENTSERVICECOUNTERDTL")) {
                    if (ServiceCounterLst == null)
                        ServiceCounterLst = new ObservableCollection<SetServiceCounterAllotmentResult>();

                    ServiceCounterLst.AddRange(pRtn?.bData as List<SetServiceCounterAllotmentResult>);
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnRemoveRoomAllotmentServiceCounter(pParam.bData as SetServiceCounterAllotmentResult);
        }
        #endregion

        private void AddServiceCounter() {
            if (RoomAllotmentResult.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveRoomAllotmentFirst);
            } else {
                var _param = new ModelBase() {
                    bData = ServiceCounterLst,
                    bActionType = ActionType.INSERT,
                    bFunctionCd = ViewModelCode.SERVICECOUNTERCONTACTDTL
                };

                if (CreatePopup(typeof(RoomAllotmentStrCounterDtlView), string.Empty, _param)) {
                    IsDirty = true;
                }
            }
        }

        private void RemoveServiceCounter(SetServiceCounterAllotmentResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "ROOMALLOTMENTNAMEDTL");
            }
        }

        private void OnRemoveRoomAllotmentServiceCounter(SetServiceCounterAllotmentResult result) {
            ServiceCounterLst.Remove(result);

            IsDirty = true;
        }

        private bool CompareRoomAllotmentDtl() {
            if (__oldRoomAllotmentResult.wCode != RoomAllotmentResult.wCode)
                return true;
            else if (__oldRoomAllotmentResult.wName != RoomAllotmentResult.wName)
                return true;
            else if (__oldRoomAllotmentResult.wRemarks != RoomAllotmentResult.wRemarks)
                return true;
            else if (__oldRoomAllotmentResult.wStatus != RoomAllotmentResult.wStatus)
                return true;
            else if (__oldRoomAllotmentResult.wSeqNo != SequenceNo)
                return true;
            else if (__oldRoomAllotmentResult.wDept != RoomAllotmentResult.wDept)
                return true;

            return false;
        }
    }
}