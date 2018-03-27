using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.Constants;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class TicketCollectionPointDtlViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TicketCollectionPointDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository __repository;
        private GetTicketCollectionPoint_MasterResult _oldTicketCollectionPointResult;
        #endregion private properties

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }
        private bool __hasShowTic;
        public bool HasShowTic {
            get { return this.__hasShowTic; }
            set {
                this.__hasShowTic = value;
                RaisePropertyChanged("HasShowTic");
            }
        }

        private bool __hasVisa;
        public bool HasVisa {
            get { return this.__hasVisa; }
            set {
                this.__hasVisa = value;
                RaisePropertyChanged("HasVisa");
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


        private bool __hasFerryTic;
        public bool HasFerryTic {
            get { return this.__hasFerryTic; }
            set {
                this.__hasFerryTic = value;
                RaisePropertyChanged("HasFerryTic");
            }
        }

        private bool __hasAirTic;
        public bool HasAirTic {
            get { return this.__hasAirTic; }
            set {
                this.__hasAirTic = value;
                RaisePropertyChanged("HasAirTic");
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
        private bool __hasCheckInService;
        public bool HasCheckInService {
            get { return this.__hasCheckInService; }
            set {
                this.__hasCheckInService = value;
                RaisePropertyChanged("HasCheckInService");
            }
        }

        private GetTicketCollectionPoint_MasterResult __TicketCollectionPointResultData;
        public GetTicketCollectionPoint_MasterResult TicketCollectionPointResultData {
            get { return __TicketCollectionPointResultData; }
            set {
                Set(() => TicketCollectionPointResultData, ref __TicketCollectionPointResultData, value);
                RaisePropertyChanged("TicketCollectionPointResultData");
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

        public TicketCollectionPointDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRMTICKETCOLLECTIONPOINTDTL;
            ModuleTitle = "CRMTICKETCOLLECTIONPOINTDTL";
            TitleName = Lang.typeCRMTICKETCOLLECTIONPOINTDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            _oldTicketCollectionPointResult = new GetTicketCollectionPoint_MasterResult();
            TicketCollectionPointResultData = new GetTicketCollectionPoint_MasterResult();
            TicketCollectionPointResultData.wStatus = (char)Status.Active;
            _oldTicketCollectionPointResult.wStatus = TicketCollectionPointResultData.wStatus;
            IsActive = true;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetTicketCollectionPoint_MasterResult _ticketCollectionPointResult = ParamIn.bData as GetTicketCollectionPoint_MasterResult;
                _oldTicketCollectionPointResult = ParamIn.bData as GetTicketCollectionPoint_MasterResult;
                if (_ticketCollectionPointResult != null) {
                    if (_ticketCollectionPointResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    TicketCollectionPointResultData.RowID = _ticketCollectionPointResult.RowID;
                    TicketCollectionPointResultData.wCode = _ticketCollectionPointResult.wCode;
                    TicketCollectionPointResultData.wName = _ticketCollectionPointResult.wName;
                    HasFerryTic = _ticketCollectionPointResult.wHasFerryTic.Equals('Y');
                    HasAirTic = _ticketCollectionPointResult.wHasAirTic.Equals('Y');
                    HasCheckInService = _ticketCollectionPointResult.wHasCheckInService.Equals('Y');
                    HasShowTic = _ticketCollectionPointResult.wHasShowTic.Equals('Y');
                    HasVisa = _ticketCollectionPointResult.wHasVisa.Equals('Y');
                    TicketCollectionPointResultData.wStatus = _ticketCollectionPointResult.wStatus;
                    TicketCollectionPointResultData.wAddress = _ticketCollectionPointResult.wAddress;
                    //TicketCollectionPointResultData.wSeqNo = _ticketCollectionPointResult.wSeqNo;
                    SequenceNo = _ticketCollectionPointResult.wSeqNo;
                    UcUpdatedbyVM.wUpdByCName = _ticketCollectionPointResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _ticketCollectionPointResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _ticketCollectionPointResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _ticketCollectionPointResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ObservableCollection<GetTicketCollectionPoint_MasterResult> record = ParamIn.bData as ObservableCollection<GetTicketCollectionPoint_MasterResult>;
                if (record != null && record.Count > 0) {
                    TicketCollectionPointResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                    SequenceNo = record.Max(obj => obj.wSeqNo) + 1;
                    _oldTicketCollectionPointResult.wSeqNo = TicketCollectionPointResultData.wSeqNo;
                } else {
                    TicketCollectionPointResultData.wSeqNo = 1;
                    SequenceNo = 1;
                    _oldTicketCollectionPointResult.wSeqNo = 1;
                }
                UcUpdatedbyVM.IsShow = false;
                _oldTicketCollectionPointResult.wHasAirTic = 'N';
                _oldTicketCollectionPointResult.wHasCheckInService = 'N';
                _oldTicketCollectionPointResult.wHasFerryTic = 'N';
                _oldTicketCollectionPointResult.wHasShowTic = 'N';
                _oldTicketCollectionPointResult.wHasVisa = 'N';
            }

            LoadData();
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(TicketCollectionPointResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(TicketCollectionPointResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            TicketCollectionPointResultData = new GetTicketCollectionPoint_MasterResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(TicketCollectionPointResultData.wCode) || TicketCollectionPointResultData.wCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollectionPoint, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrEmpty(TicketCollectionPointResultData.wName) || TicketCollectionPointResultData.wName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollectionPoint, " " + Lang.wName)));
                return false;
            } else if (SequenceNo == null || SequenceNo.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollectionPoint, " " + Lang.wSeqNo)));
                return false;
            } /*else if (string.IsNullOrEmpty(TicketCollectionPointResultData.wSeqNo.ToString())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollectionPoint, " " + Lang.wSeqNo)));
                return false;
            }*/ else if (TicketCollectionPointResultData.wStatus == '\0') {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollectionPoint, " " + Lang.wStatus)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                List<SetTicketCollectionPointResult> list = new List<SetTicketCollectionPointResult>();
                list.Add(
                     new SetTicketCollectionPointResult {
                         RowID = TicketCollectionPointResultData.RowID,
                         wCode = TicketCollectionPointResultData.wCode,
                         wName = TicketCollectionPointResultData.wName,
                         wIsFerryTic = (HasFerryTic) ? 'Y' : 'N',
                         wIsAirTic = (HasAirTic) ? 'Y' : 'N',
                         wIsCheckInService = (HasCheckInService) ? 'Y' : 'N',
                         wIsShowTic = (HasShowTic) ? 'Y' : 'N',
                         wIsVisa = (HasVisa) ? 'Y' : 'N',
                         wSeqNo = (int)SequenceNo,
                         wStatus = TicketCollectionPointResultData.wStatus,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = DateTime.Now,
                         wAddress = TicketCollectionPointResultData.wAddress
                     });

                SetTicketCollectionPointRt rt = new SetTicketCollectionPointRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                var _rp = __repository.SetTicketCollectionPoint(rt, ParamIn.bActionType);

                if (_rp?.msg == "OK") {
                    CRM.Share.Global.OptionLst.TicketCollectionPointLst.ClearTicketCollectionPointLst();//取票地点有更新，则清空重新Load 取票地点
                    ShowMessage(DialogType.Information, string.Format("{0} - {1}", ParamIn.bActionType.ToString(), Lang.global_msgSuccess));
                    Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", ParamIn.bActionType.ToString(), _rp?.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Travel Agency", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareTicketCollectionPointDtl();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetTicketCollectionPoint_MasterResult result = _oldTicketCollectionPointResult;
                List<SetTicketCollectionPointResult> list = new List<SetTicketCollectionPointResult>();
                list.Add(
                    new SetTicketCollectionPointResult {
                        RowID = result.RowID,
                        wStatus = 'A',
                        wIsFerryTic = 'Y',
                        wIsAirTic = 'Y',
                        wIsCheckInService = 'Y',
                        wIsShowTic = 'Y',
                        wIsVisa = 'Y',
                        wUpdBy = base.UpdateUserRid ?? 0,
                    });
                SetTicketCollectionPointRt rt = new SetTicketCollectionPointRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                SetTicketCollectionPointRp _rp = __repository.SetTicketCollectionPoint(rt, ActionType.DELETE);
                if (_rp.msg.Equals("OK")) {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Service Counter Delete", ex.Message));
            }

        }
        #endregion
        #endregion

        private bool CompareTicketCollectionPointDtl() {
            char wHasAirTic = HasAirTic == true ? 'Y' : 'N';
            char wHasFerryTic = HasFerryTic == true ? 'Y' : 'N';
            char wHasShowTic = HasShowTic == true ? 'Y' : 'N';
            char wHasVisa = HasVisa == true ? 'Y' : 'N';
            char wHasCheckInService = HasCheckInService == true ? 'Y' : 'N';

            if (TicketCollectionPointResultData.wCode != _oldTicketCollectionPointResult.wCode)
                return true;
            if (wHasAirTic != _oldTicketCollectionPointResult.wHasAirTic)
                return true;
            if (wHasFerryTic != _oldTicketCollectionPointResult.wHasFerryTic)
                return true;
            if (wHasShowTic != _oldTicketCollectionPointResult.wHasShowTic)
                return true;
            if (wHasVisa != _oldTicketCollectionPointResult.wHasVisa)
                return true;
            if (TicketCollectionPointResultData.wName != _oldTicketCollectionPointResult.wName)
                return true;
            if (SequenceNo != _oldTicketCollectionPointResult.wSeqNo)
                return true;
            if (TicketCollectionPointResultData.wStatus != _oldTicketCollectionPointResult.wStatus)
                return true;
            if (wHasCheckInService != _oldTicketCollectionPointResult.wHasCheckInService)
                return true;


            return false;
        }
        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        private void LoadData() {
            IsBusy = true;
            try {

                ObservableCollection<Option> statusList = new ObservableCollection<Option>();
                foreach (Option result in CRMStatusOptionLst.Options)
                    statusList.Add(new Option { Title = result.Title, Key = result.Key.ToString() });
                StatusLst = statusList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

    }

}
