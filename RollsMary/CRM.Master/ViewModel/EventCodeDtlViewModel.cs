using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace CRM.Master.ViewModel {
    class EventCodeDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<EventCodeDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region Constructor
        public EventCodeDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
            EventCodeResultData = new GetEventCodeResult();
        }
        #endregion

        #region private properties
        private IMasterRepository __repository;
        private GetEventCodeResult __eventCodeResultData;
        private List<Option> __statusLst;
        private List<Option> __regionLst;
        private GetEventCodeResult _oldEventCodeResultData;

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        #endregion

        #region Public Properties

        public List<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private bool _isActive;
        public bool IsActive {
            get { return this._isActive; }
            set {
                Set(() => IsActive, ref _isActive, value);
                RaisePropertyChanged("IsActive");
            }
        }

        public List<Option> RegionLst {
            get { return this.__regionLst; }
            set {
                Set(() => RegionLst, ref __regionLst, value);
                RaisePropertyChanged("RegionLst");
            }
        }

        public GetEventCodeResult EventCodeResultData {
            get { return __eventCodeResultData; }
            set {
                Set(() => EventCodeResultData, ref __eventCodeResultData, value);
                RaisePropertyChanged("EventCodeResultData");
            }
        }

        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                }
                return __ucUpdatedbyVM;
            }
        }

        private Option __selectedRegion;
        public Option SelectedRegion {
            get {
                return __selectedRegion;
            }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                if (EventCodeResultData != null) {
                    EventCodeResultData.wRegion = value != null ? value.Key : string.Empty;
                }
            }
        }
        private string _regionName;
        public string RegionName {
            get { return this._regionName; }
            set {
                Set(() => RegionName, ref _regionName, value);
            }
        }
        #endregion

        #region Public Function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.EVENTCODEDTL;
            ModuleTitle = "EVENTCODEDTL";
            TitleName = Lang.typeEVENTCODEDTL_Core;
            base.Set_ViewModel();

        }
        public override void Preload() {
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.SearchCommand, false);

            _oldEventCodeResultData = new GetEventCodeResult();
            IsActive = true;
            LoadDropDownData();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                EventCodeResultData = new GetEventCodeResult();
                EventCodeResultData = (ParamIn.bData as GetEventCodeResult);
                // _oldEventCodeResultData= (ParamIn.bData as GetEventCodeResult);
                _oldEventCodeResultData = (GetEventCodeResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
                EventCodeResultData.RowID = EventCodeResultData.RowID;
                EventCodeResultData.wEventCode = EventCodeResultData.wEventCode;
                EventCodeResultData.wCName = EventCodeResultData.wCName;
                EventCodeResultData.wEName = EventCodeResultData.wEName;
                EventCodeResultData.wRegion = EventCodeResultData.wRegion;
                if (RegionLst != null && RegionLst.Count > 0 && EventCodeResultData.wRegion != null) {
                    SelectedRegion = RegionLst.Where(obj => obj.Key == EventCodeResultData.wRegion).FirstOrDefault();
                }
                EventCodeResultData.wStartDt = EventCodeResultData.wStartDt;
                EventCodeResultData.wEndDt = EventCodeResultData.wEndDt;
                EventCodeResultData.wRemark = EventCodeResultData.wRemark;
                EventCodeResultData.wYear = EventCodeResultData.wYear;
                EventCodeResultData.wStatus = EventCodeResultData.wStatus;
                UcUpdatedbyVM.wUpdByCName = EventCodeResultData.wUpdByCName;
                UcUpdatedbyVM.wUpdDt = EventCodeResultData.wUpdDt;
                UcUpdatedbyVM.wCreateDate = EventCodeResultData.wCrtDt;
                UcUpdatedbyVM.wCreatedByCName = EventCodeResultData.wCreatedByCName;
                UcUpdatedbyVM.IsShow = true;
                if (EventCodeResultData.wStatus.Equals('T')) {
                    Set_CommandEnable(CommandLst.ResetCommand, false);
                    IsActive = false;
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                EventCodeResultData.wStatus = 'A';
                UcUpdatedbyVM.IsShow = false;
                _oldEventCodeResultData.wStatus = 'A';
                EventCodeResultData.wStartDt = DateTime.Now;
                EventCodeResultData.wEndDt = DateTime.Now;

            }
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(EventCodeResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(EventCodeResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            base.Preload();
        }


        #endregion

        #region Private Function
        private void LoadDropDownData() {
            StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS").ToList();
            RegionLst = Helper.Utils.GetLookupList("REGION").ToList();
        }
        #endregion

        #region Command

        #region Save command
        public override bool Before_SaveCommand() {
            //地區
            if (SelectedRegion == null) {
                if (!string.IsNullOrWhiteSpace(RegionName) && RegionLst != null && RegionLst.Count > 0) {
                    if (RegionLst.Where(obj => obj.Title == RegionName).ToList().Count == 0) {
                        RegionName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wRegion)));
                        return false;
                    } else {
                        SelectedRegion = RegionLst.Where(dl => dl.Title == RegionName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(RegionName) && (RegionLst == null || RegionLst.Count == 0)) {
                    RegionName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wRegion)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(EventCodeResultData.wEventCode) || EventCodeResultData.wEventCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wEventCode, " " + Lang.wEventCode)));
                IsDirty = false;
                return false;
            } else if (EventCodeResultData.wStatus.Equals('\0')) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wEventCode, " " + Lang.wStatus)));
                IsDirty = false;
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                List<SetEventCodeResult> list = new List<SetEventCodeResult>();
                list.Add(
                     new SetEventCodeResult {
                         RowID = EventCodeResultData.RowID,
                         wEventCode = EventCodeResultData.wEventCode,
                         wCName = string.IsNullOrWhiteSpace(EventCodeResultData.wCName) ? string.Empty : EventCodeResultData.wCName,
                         wEName = string.IsNullOrWhiteSpace(EventCodeResultData.wEName) ? string.Empty : EventCodeResultData.wEName,
                         wRegion = string.IsNullOrWhiteSpace(EventCodeResultData.wRegion) ? string.Empty : EventCodeResultData.wRegion,
                         wStartDt = (EventCodeResultData.wStartDt)?.Date,
                         wEndDt = (EventCodeResultData.wEndDt)?.Date,
                         wRemark = string.IsNullOrWhiteSpace(EventCodeResultData.wRemark) ? string.Empty : EventCodeResultData.wRemark,
                         wYear = string.IsNullOrWhiteSpace(EventCodeResultData.wYear) ? string.Empty : EventCodeResultData.wYear,
                         wStatus = EventCodeResultData.wStatus,
                         wCrtBy = base.UpdateUserRid ?? 0,
                         wCrtDt = DateTime.Now,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = DateTime.Now,
                     });
                SetEventCodeRt rt = new SetEventCodeRt();
                SetEventCodeRp rp = new SetEventCodeRp();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                rp = __repository.SetEventCode(rt, ParamIn.bActionType);
                if (!rp.msg.Equals("OK") || rp.msg.Contains("50001")) {
                    string _msg = rp.msg.Replace("(50001)", "");
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wEventCode, ParamIn.bActionType.ToString(), _msg));
                } else {
                    CRM.Share.Global.OptionLst.EventCodeLst.ClearEventCodeLst();
                    ShowMessage(DialogType.Information, string.Format("{0}{1}", Lang.wEventCode, Lang.Msg_SaveSuccess));
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wEventCode, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                EventCodeResultData = new GetEventCodeResult();
                LoadDropDownData();
            }
            base.Run_ResetCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareEventCodeDtl();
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
                GetEventCodeResult result = _oldEventCodeResultData;
                List<SetEventCodeResult> list = new List<SetEventCodeResult>();
                list.Add(
                    new SetEventCodeResult {
                        RowID = result.RowID,
                        wEventCode = result.wEventCode,
                        wCName = result.wCName,
                        wEName = result.wEName,
                        wRegion = result.wRegion,
                        wStartDt = (DateTime)result.wStartDt,
                        wEndDt = (DateTime)result.wEndDt,
                        wRemark = result.wRemark,
                        wYear = result.wYear,
                        wStatus = 'A',
                        wCrtBy = result.wCrtBy,
                        wCrtDt = result.wCrtDt,
                        wUpdDt = DateTime.Now,
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetEventCodeRt rt = new SetEventCodeRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                __repository.SetEventCode(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.wEventCode, ex.Message));
            }
            base.Run_DelCommand();
            base.Run_CloseCommand();
        }
        #endregion
        #endregion

        #region PrivateMethods
        private bool CompareEventCodeDtl() {

            if (EventCodeResultData.wCName != _oldEventCodeResultData.wCName)
                return true;
            else if (EventCodeResultData.wEName != _oldEventCodeResultData.wEName)
                return true;
            else if (EventCodeResultData.wEndDt != _oldEventCodeResultData.wEndDt)
                return true;
            else if (EventCodeResultData.wEventCode != _oldEventCodeResultData.wEventCode)
                return true;
            else if (EventCodeResultData.wRegion != _oldEventCodeResultData.wRegion)
                return true;
            else if (EventCodeResultData.wRemark != _oldEventCodeResultData.wRemark)
                return true;
            else if (EventCodeResultData.wStartDt != _oldEventCodeResultData.wStartDt)
                return true;
            else if (EventCodeResultData.wStatus != _oldEventCodeResultData.wStatus)
                return true;
            else if (EventCodeResultData.wYear != _oldEventCodeResultData.wYear)
                return true;

            return false;
        }
        #endregion
    }
}
