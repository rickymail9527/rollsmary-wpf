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
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class HotelRoomNameSettingDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelRoomNameSettingDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository __repository;
        private GetHotelRoom_MasterResult _oldHotelRoomResult;
        #endregion private properties

        private string __wCreatedBy;
        public string wCreatedBy {
            get { return this.__wCreatedBy; }
            set {
                Set(() => wCreatedBy, ref __wCreatedBy, value);
            }
        }
        private string __hotelName;
        public string HotelName {
            get { return this.__hotelName; }
            set {
                Set(() => HotelName, ref __hotelName, value);
            }
        }

        public bool __isEditMode;
        public bool IsEditMode {
            get { return this.__isEditMode; }
            set {
                Set(() => IsEditMode, ref __isEditMode, value);
            }
        }

        private Int32? __sequenceNo;
        public Int32? SequenceNo {
            get { return __sequenceNo; }
            set {
                Set(() => SequenceNo, ref __sequenceNo, value);
            }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return this.__hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        private GetHotelRoom_MasterResult __HotelRoomResultData;
        public GetHotelRoom_MasterResult HotelRoomResultData {
            get { return __HotelRoomResultData; }
            set { Set(() => HotelRoomResultData, ref __HotelRoomResultData, value); }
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

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get {
                return __selectedHotel;
            }
            set {
                Set(() => SelectedHotel, ref __selectedHotel, value);
                if (HotelRoomResultData != null) { HotelRoomResultData.wHotelRid = value != null ? Convert.ToInt64(value.Key) : 0; }
            }
        }

        public HotelRoomNameSettingDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HOTELROOMNAMESETTINGDTL;
            ModuleTitle = "HOTELROOMNAMESETTINGDTL";
            TitleName = Lang.typeHOTELROOMNAMESETTINGDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            HotelRoomResultData = new GetHotelRoom_MasterResult();
            _oldHotelRoomResult = new GetHotelRoom_MasterResult();
            IsActive = true;
            HotelRoomResultData.wStatus = (char)Status.Active;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetHotelRoom_MasterResult _hotelRoomResult = ParamIn.bData as GetHotelRoom_MasterResult;
                _oldHotelRoomResult = ParamIn.bData as GetHotelRoom_MasterResult;
                if (_hotelRoomResult != null) {
                    if (_hotelRoomResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    HotelRoomResultData.RowID = _hotelRoomResult.RowID;
                    HotelRoomResultData.wHotelRid = _hotelRoomResult.wHotelRid;
                    HotelRoomResultData.wHotelEname = _hotelRoomResult.wHotelEname;
                    HotelRoomResultData.wName = _hotelRoomResult.wName;
                    HotelRoomResultData.wEname = _hotelRoomResult.wEname;
                    HotelRoomResultData.wJname = _hotelRoomResult.wJname;
                    HotelRoomResultData.wThname = _hotelRoomResult.wThname;
                    HotelRoomResultData.wKname = _hotelRoomResult.wKname;
                    HotelRoomResultData.wRoomCode = _hotelRoomResult.wRoomCode;
                    HotelRoomResultData.wRemarks = _hotelRoomResult.wRemarks;
                    HotelRoomResultData.wSeqNo = _hotelRoomResult.wSeqNo;
                    HotelRoomResultData.wStatus = _hotelRoomResult.wStatus;
                    SequenceNo = _hotelRoomResult.wSeqNo;

                    UcUpdatedbyVM.wUpdByCName = _hotelRoomResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _hotelRoomResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _hotelRoomResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _hotelRoomResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                    IsEditMode = true;
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ObservableCollection<GetHotelRoom_MasterResult> record = ParamIn.bData as ObservableCollection<GetHotelRoom_MasterResult>;
                if (record != null && record.Count > 0) {
                    HotelRoomResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                    SequenceNo = record.Max(obj => obj.wSeqNo) + 1;
                } else {
                    HotelRoomResultData.wSeqNo = 1;
                    SequenceNo = 1;
                }
                HotelRoomResultData.wStatus = 'A';
                IsEditMode = false;
                _oldHotelRoomResult.wStatus = HotelRoomResultData.wStatus;
                _oldHotelRoomResult.wSeqNo = HotelRoomResultData.wSeqNo;
            }
            wCreatedBy = LoginInfo.wUserId;
            HotelRoomResultData.wCrtDt = DateTime.Now;
            LoadHotelList();
            StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(HotelRoomResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(HotelRoomResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            HotelRoomResultData = new GetHotelRoom_MasterResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            //酒店名稱
            if (SelectedHotel == null) {
                if (!string.IsNullOrWhiteSpace(HotelName) && HotelLst != null && HotelLst.Count > 0) {
                    if (HotelLst.Where(obj => obj.Title == HotelName).ToList().Count == 0) {
                        HotelName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wHotelName)));
                        return false;
                    } else {
                        SelectedHotel = HotelLst.Where(dl => dl.Title == HotelName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(HotelName) && (HotelLst == null || HotelLst.Count == 0)) {
                    HotelName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wHotelName)));
                    return false;
                }
            }
            if (HotelRoomResultData.wHotelRid.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRoom, " " + Lang.wHotelName)));
                return false;
            } else if (string.IsNullOrWhiteSpace(HotelRoomResultData.wRoomCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRoom, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrWhiteSpace(HotelRoomResultData.wName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRoom, " " + Lang.wName)));
                return false;
            } else if (SequenceNo == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRoom, " " + Lang.wSeqNo)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {

                if (HotelRoomResultData.wRemarks == null)
                    HotelRoomResultData.wRemarks = string.Empty;
                if (HotelRoomResultData.wEname == null)
                    HotelRoomResultData.wEname = string.Empty;
                if (HotelRoomResultData.wJname == null)
                    HotelRoomResultData.wJname = string.Empty;
                if (HotelRoomResultData.wThname == null)
                    HotelRoomResultData.wThname = string.Empty;
                if (HotelRoomResultData.wKname == null)
                    HotelRoomResultData.wKname = string.Empty;

                List<SetHotelRoomResult> list = new List<SetHotelRoomResult>();
                list.Add(
                     new SetHotelRoomResult {
                         RowID = HotelRoomResultData.RowID,
                         wHotelRid = HotelRoomResultData.wHotelRid,
                         wCode = HotelRoomResultData.wRoomCode,
                         wName = HotelRoomResultData.wName,
                         wEname = HotelRoomResultData.wEname,
                         wJname = HotelRoomResultData.wJname,
                         wThname = HotelRoomResultData.wThname,
                         wKname = HotelRoomResultData.wKname,
                         wRemarks = HotelRoomResultData.wRemarks,
                         // wSeqNo = HotelRoomResultData.wSeqNo,
                         wSeqNo = (int)SequenceNo,
                         wStatus = HotelRoomResultData.wStatus,//'A',
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = DateTime.Now,
                     });

                SetHotelRoomRt rt = new SetHotelRoomRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                var _rp = __repository.SetHotelRoom(rt, ParamIn.bActionType);
                if (_rp?.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Room Name Setting", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Room Name Setting", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareHotelRoomSetting();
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
                GetHotelRoom_MasterResult result = _oldHotelRoomResult;
                List<SetHotelRoomResult> list = new List<SetHotelRoomResult>();
                list.Add(
                    new SetHotelRoomResult {
                        RowID = result.RowID,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wStatus = 'T',
                    });
                SetHotelRoomRt rt = new SetHotelRoomRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                __repository.SetHotelRoom(rt, ActionType.DELETE);
                if (__repository.SetHotelRoom(rt, ActionType.DELETE).msg.Equals("OK")) {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Hotel Room Delete", ex.Message));
            }
        }
        #endregion

        #endregion

        private bool CompareHotelRoomSetting() {
            if (_oldHotelRoomResult.wRoomCode != HotelRoomResultData.wRoomCode)
                return true;
            else if (_oldHotelRoomResult.wEname != HotelRoomResultData.wEname)
                return true;
            else if (_oldHotelRoomResult.wHotelRid != HotelRoomResultData.wHotelRid)
                return true;
            else if (_oldHotelRoomResult.wName != HotelRoomResultData.wName)
                return true;
            else if (_oldHotelRoomResult.wJname != HotelRoomResultData.wJname)
                return true;
            else if (_oldHotelRoomResult.wKname != HotelRoomResultData.wKname)
                return true;
            else if (_oldHotelRoomResult.wStatus != HotelRoomResultData.wStatus)
                return true;
            else if (_oldHotelRoomResult.wThname != HotelRoomResultData.wThname)
                return true;

            return false;
        }

        private async void LoadHotelList() {

            ObservableCollection<Option> _hotelList = new ObservableCollection<Option>();
            GetHotelRt _rt = new GetHotelRt() {
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            };
            GetHotelRp _rp = await __repository.GetHotelAsync(_rt);

            _hotelList.Add(new Option { Title = string.Empty, Key = " " });
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {

                foreach (GetHotel_MasterResult result in _rp.wLst)
                    _hotelList.Add(new Option { Title = result.wHotelCode + " - " + result.wName, Key = result.RowID.ToString() });
            }
            HotelLst = new ObservableCollection<Option>(from i in _hotelList orderby i.Title select i);
            if (HotelLst != null && HotelLst.Count > 0 && HotelRoomResultData != null && HotelRoomResultData.wHotelRid > 0) {
                SelectedHotel = HotelLst.Where(obj => obj.Key == HotelRoomResultData.wHotelRid.ToString()).FirstOrDefault();
            }
        }



    }
}
