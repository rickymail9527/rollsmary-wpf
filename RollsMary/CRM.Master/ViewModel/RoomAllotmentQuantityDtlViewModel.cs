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
    public class RoomAllotmentQuantityDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomAllotmentQuantityDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMasterRepository __repository;
        private GetAllotmentHotelResult _oldAllotmentHotelResult;
        #endregion private properties

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return this.__hotelLst; }
            set {
                Set(() => HotelLst, ref __hotelLst, value);
                RaisePropertyChanged("HotelLst");
            }
        }

        private Provider.HotelRoomSuggestionProvider __hotelroomProvider;
        public Provider.HotelRoomSuggestionProvider HotelroomProvider {
            get { return __hotelroomProvider; }
            set { Set<Provider.HotelRoomSuggestionProvider>(() => HotelroomProvider, ref __hotelroomProvider, value); }
        }

        private ObservableCollection<Option> __RoomLst;
        public ObservableCollection<Option> RoomLst {
            get { return this.__RoomLst; }
            set {
                Set(() => RoomLst, ref __RoomLst, value);
                if (value != null) {
                    this.HotelroomProvider = new Provider.HotelRoomSuggestionProvider(value?.Select(roomLst => new Option { Key = roomLst.Key, Title = roomLst.Title }).ToList());
                }

            }
        }

        private bool __IsShow;
        public bool IsShow {
            get { return this.__IsShow; }
            set {
                Set(() => IsShow, ref __IsShow, value);
                RaisePropertyChanged("IsShow");
            }
        }

        private bool __IsSPeriod;
        public bool IsSPeriod {
            get { return this.__IsSPeriod; }
            set {
                Set(() => IsSPeriod, ref __IsSPeriod, value);
                RaisePropertyChanged("IsSPeriod");
                if (IsSPeriod == false) {
                    wEndDate = null;
                }
            }
        }

        private DateTime? __wStartDate;
        public DateTime? wStartDate {
            get { return this.__wStartDate; }
            set {
                Set(() => wStartDate, ref __wStartDate, value);
                RaisePropertyChanged("wStartDate");
            }
        }

        private DateTime? __wEndDate;
        public DateTime? wEndDate {
            get { return this.__wEndDate; }
            set {
                Set(() => wEndDate, ref __wEndDate, value);
                RaisePropertyChanged("wStartDate");
            }
        }

        private long __hotelId;
        public long HotelId {
            get { return this.__hotelId; }
            set {
                Set(() => HotelId, ref __hotelId, value);
                LoadRoomDropDown();
            }
        }

        private long __roomId;
        public long RoomId {
            get { return this.__roomId; }
            set {
                Set(() => RoomId, ref __roomId, value);
                RaisePropertyChanged("RoomId");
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

        private GetAllotmentHotelResult __RoomAllotmentQuantityResultData;
        public GetAllotmentHotelResult RoomAllotmentQuantityResultData {
            get { return __RoomAllotmentQuantityResultData; }
            set {
                Set(() => RoomAllotmentQuantityResultData, ref __RoomAllotmentQuantityResultData, value);
                RaisePropertyChanged("RoomAllotmentQuantityResultData");
            }
        }

        private ObservableCollection<GetAllotmentHotelDtlResult> __RoomAllotmentQuantityDtlData;
        public ObservableCollection<GetAllotmentHotelDtlResult> RoomAllotmentQuantityDtlData {
            get { return __RoomAllotmentQuantityDtlData; }
            set { Set(() => RoomAllotmentQuantityDtlData, ref __RoomAllotmentQuantityDtlData, value); }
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
                RaisePropertyChanged("StatusLst");
            }
        }
        private Option __selectedHotel;
        public Option SelectedHotel {
            get {
                return __selectedHotel;
            }
            set {
                Set(() => SelectedHotel, ref __selectedHotel, value);
                HotelId = value != null ? Convert.ToInt64(value.Key) : 0;
            }
        }
        private Option __selectedHotelRoom;
        public Option SelectedHotelRoom {
            get { return this.__selectedHotelRoom; }
            set {
                Set(() => SelectedHotelRoom, ref __selectedHotelRoom, value);
                RoomId = value != null ? Convert.ToInt64(value.Key) : 0;
            }
        }
        private string __hotelName;
        public string HotelName {
            get { return __hotelName; }
            set {
                Set(() => HotelName, ref __hotelName, value);
            }
        }
        private string __roomName;
        public string RoomName {
            get { return __roomName; }
            set {
                Set(() => RoomName, ref __roomName, value);
            }
        }
        public RoomAllotmentQuantityDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        private Option __selectedDepartment;
        public Option SelectedDepartment {
            get { return __selectedDepartment; }
            set {
                Set(() => SelectedDepartment, ref __selectedDepartment, value);
                RoomAllotmentQuantityResultData.wDepartment = value?.Key ?? string.Empty;
            }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMALLOTMENTQTYDTL;
            ModuleTitle = "ROOMALLOTMENTQTYDTL";
            TitleName = Lang.typeROOMALLOTMENTQUANTITYDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //2017-8-8 Fix新加的Role 當不點選權限時，會出現頁面可點，但Click后沒反應的現象，所以去掉true的command設定
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            RoomAllotmentQuantityResultData = new GetAllotmentHotelResult();
            _oldAllotmentHotelResult = new GetAllotmentHotelResult();
            RoomAllotmentQuantityResultData.wStatus = (char)Status.Active;
            IsActive = true;
            LoadDepartment();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetAllotmentHotelResult _allotmentHotelResult = ParamIn.bData as GetAllotmentHotelResult;
                _oldAllotmentHotelResult = ParamIn.bData as GetAllotmentHotelResult;
                if (_allotmentHotelResult != null) {
                    if (_allotmentHotelResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }

                    RoomAllotmentQuantityResultData.RowID = _allotmentHotelResult.RowID;
                    RoomAllotmentQuantityResultData.wHotelRid = HotelId = _allotmentHotelResult.wHotelRid;
                    RoomAllotmentQuantityResultData.wRoomRid = RoomId = _allotmentHotelResult.wRoomRid;
                    RoomAllotmentQuantityResultData.wIsSpecialDate = _allotmentHotelResult.wIsSpecialDate;
                    RoomAllotmentQuantityResultData.wSeqNo = _allotmentHotelResult.wSeqNo;
                    RoomAllotmentQuantityResultData.wDepartment = _allotmentHotelResult.wDepartment;
                    wStartDate = _allotmentHotelResult.wStartDt;
                    wEndDate = _allotmentHotelResult.wEndDt;
                    SequenceNo = _allotmentHotelResult.wSeqNo;
                    LoadRoomAllotmentQuantityDtl(RoomAllotmentQuantityResultData.RowID);
                    RoomAllotmentQuantityResultData.wStatus = _allotmentHotelResult.wStatus;

                    UcUpdatedbyVM.wUpdByCName = _allotmentHotelResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _allotmentHotelResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _allotmentHotelResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _allotmentHotelResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                    if (RoomAllotmentQuantityResultData.wIsSpecialDate == 'Y')
                        IsSPeriod = true;
                    else
                        IsSPeriod = false;

                    // Do not show the first element by default.
                    if ((DepartmentLst?.Count ?? 0) > 0) {
                        SelectedDepartment = DepartmentLst.FirstOrDefault(w => w.Key == RoomAllotmentQuantityResultData.wDepartment);
                    }

                    Set_CommandEnable(CommandLst.ResetCommand, false);
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ObservableCollection<GetAllotmentHotelResult> record = ParamIn.bData as ObservableCollection<GetAllotmentHotelResult>;
                if (record != null && record.Count > 0) {
                    RoomAllotmentQuantityResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                    SequenceNo = record.Max(obj => obj.wSeqNo) + 1;
                } else {
                    RoomAllotmentQuantityResultData.wSeqNo = 1;
                    SequenceNo = 1;
                }

                RoomAllotmentQuantityResultData.wStatus = 'A';
                _oldAllotmentHotelResult.wStatus = RoomAllotmentQuantityResultData.wStatus;
                _oldAllotmentHotelResult.wSeqNo = RoomAllotmentQuantityResultData.wSeqNo;
                _oldAllotmentHotelResult.wIsSpecialDate = 'N';
                wStartDate = DateTime.Now;
                wEndDate = DateTime.Now;
                IsSPeriod = false;
                // Do not show the first element by default.
                if ((DepartmentLst?.Count ?? 0) > 0) {
                    SelectedDepartment = DepartmentLst.FirstOrDefault(w => w.Key == LoginInfo.wDept) ?? DepartmentLst[0];
                }

            }

            RoomAllotmentQuantityResultData.wCrtDt = DateTime.Now;
            LoadHotelDropDown();
            StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(RoomAllotmentQuantityResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(RoomAllotmentQuantityResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));

            base.Preload();
        }

        #region Command

        private ICommand __addRoomAllotmentQtyWithDtlMappingCmd;
        public ICommand AddRoomAllotmentQtyWithDtlMappingCmd {
            get {
                if (__addRoomAllotmentQtyWithDtlMappingCmd == null) {
                    __addRoomAllotmentQtyWithDtlMappingCmd = new RelayCommand(() => AddRoomAllotmentQtyWithDtlMapping());
                }

                return __addRoomAllotmentQtyWithDtlMappingCmd;
            }
        }

        private void AddRoomAllotmentQtyWithDtlMapping() {
            if (RoomAllotmentQuantityResultData.RowID > 0) {
                ModelBase _param = new ModelBase() { bData = RoomAllotmentQuantityDtlData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ROOMALLOTMENTQTYWITHDTLMAPPING };
                bool isNew = CreatePopup(typeof(RoomAllotmentQtyWithDtlMappingView), "", _param, true, ActionType.INSERT);
                if (isNew)
                    IsDirty = true;
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveRoomAllotmentFirst);
            }
        }

        #region ResetCommand
        public override void Run_ResetCommand() {
            RoomAllotmentQuantityResultData = new GetAllotmentHotelResult();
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
            //房間類型
            if (SelectedHotelRoom == null) {
                if (!string.IsNullOrWhiteSpace(RoomName) && RoomLst != null && RoomLst.Count > 0) {
                    if (RoomLst.Where(obj => obj.Title == RoomName).ToList().Count == 0) {
                        RoomName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtRoom)));
                        return false;
                    } else {
                        SelectedHotelRoom = RoomLst.Where(dl => dl.Title == RoomName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(RoomName) && (RoomLst == null || RoomLst.Count == 0)) {
                    RoomName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtRoom)));
                    return false;
                }
            }
            if (HotelId.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoomAllotmentQuantity, " " + Lang.wHotelName)));
                return false;
            } else if (RoomId.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoomAllotmentQuantity, " " + Lang.txtRoom)));
                return false;
            } else if (wStartDate == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoomAllotmentQuantity, " " + Lang.wStartDate)));
                return false;
            } else if (wStartDate > wEndDate && IsSPeriod) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData + " - " + string.Concat(Lang.wRoomAllotmentQuantity, " " + Lang.wStartDate)));
                return false;
            } else if (SequenceNo == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoomAllotmentQuantity, " " + Lang.wSeqNo)));
                return false;
            } else if (RoomAllotmentQuantityResultData.wStatus == null || RoomAllotmentQuantityResultData.wStatus == '\0') {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoomAllotmentQuantity, " " + Lang.wStatus)));
                return false;
            } else if (IsSPeriod && wEndDate == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRoomAllotmentQuantity, " " + Lang.wEndDate)));
                return false;
            }

            if (IsSPeriod) {
                GetAllotmentHotelResult getHotelAllotmentQuantityResult = GetRecord();
                if (getHotelAllotmentQuantityResult != null) {
                    ShowMessage(DialogType.Caution, string.Format("{0} : {1}  -  {2} {3} {0} : {4}  -  {5} {6}", Lang.wSpecialPeriod,
                       getHotelAllotmentQuantityResult.wStartDt.ToShortDateString(), ((DateTime)getHotelAllotmentQuantityResult.wEndDt).ToShortDateString(), Lang.wAnd,
                       ((DateTime)wStartDate).ToShortDateString(), ((DateTime)wEndDate).ToShortDateString(),
                       Lang.global_msgInfoCannotBeExistedAtTheSameTime));
                    return false;
                }
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                RoomAllotmentQuantityResultData.wStartDt = (DateTime)wStartDate;
                if (wEndDate != null)
                    RoomAllotmentQuantityResultData.wEndDt = (DateTime)wEndDate;

                RoomAllotmentQuantityResultData.wHotelRid = HotelId;

                RoomAllotmentQuantityResultData.wRoomRid = RoomId;

                if (IsSPeriod == true)
                    RoomAllotmentQuantityResultData.wIsSpecialDate = 'Y';
                else
                    RoomAllotmentQuantityResultData.wIsSpecialDate = 'N';

                ActionAllotmentHotelSubRt actionResult = new ActionAllotmentHotelSubRt();
                actionResult.pAllotmentHotelResult = new SetAllotmentHotelResult {
                    RowID = RoomAllotmentQuantityResultData.RowID,
                    wHotelRid = RoomAllotmentQuantityResultData.wHotelRid,
                    wRoomRid = RoomAllotmentQuantityResultData.wRoomRid,
                    wIsSpecialDate = RoomAllotmentQuantityResultData.wIsSpecialDate,
                    wStartDate = RoomAllotmentQuantityResultData.wStartDt,
                    wEndDate = RoomAllotmentQuantityResultData.wEndDt,
                    // wSeqNo = RoomAllotmentQuantityResultData.wSeqNo,
                    wSeqNo = (int)SequenceNo,
                    wStatus = RoomAllotmentQuantityResultData.wStatus, //'A',
                    wCrtDt = DateTime.Now,
                    wCrtBy = base.UpdateUserRid ?? 0,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now,
                    wDepartment = RoomAllotmentQuantityResultData.wDepartment

                };

                actionResult.pAllotmentHotelDtlResults = LoadRoomAllotmentQuantityDtlLst(RoomAllotmentQuantityDtlData).ToArray();

                //中止操作，要这样设置 才会T掉eAllotmentHotelDaily表的相关数据，同时也check 是否可用做中止操作
                if (RoomAllotmentQuantityResultData.wStatus == 'T') {
                    actionResult.pAllotmentHotelDtlResults = (new List<SetAllotmentHotelDtlResult>()).ToArray();
                }

                // ParamIn.bActionType = ActionType.DELETE;

                ActionAllotmentHotelRt _rt = new ActionAllotmentHotelRt();
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pResult = actionResult;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;

                ActionAllotHotelRp _rp = __repository.ActionAllotmentHotel(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    if (_rp.ErrCode.HasValue && _rp.ErrCode == 50000)
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Room Allotment Details", ParamIn.bActionType.ToString(), string.Format(Lang.global_RoomAllotmentQuantityUpdateMsg, _rp.msg)));
                    else
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Room Allotment Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    if (_rp.wAllotmentHotelRid > 0) {
                        RoomAllotmentQuantityResultData.RowID = _rp.wAllotmentHotelRid;
                    }

                    ParamIn.bActionType = ActionType.UPDATE;
                    Set_ViewModel();
                    _oldAllotmentHotelResult = RoomAllotmentQuantityResultData;
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    //Run_CloseCommand();
                }

                //Run_CloseCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Room Allotment Quantity ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }

            base.Run_SaveCommand();
        }

        private void SaveRoomAllotmentQtyResult() {
        }

        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareRoomAllotmentQuantity();
            }

            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }

        #endregion

        #region Remove Allotment Quantity
        private ICommand __removeAllotmentQuantity;
        public ICommand RemoveAllotmentQuantity {
            get {
                if (__removeAllotmentQuantity == null)
                    __removeAllotmentQuantity = new RelayCommand<object>((param) => RemoveAllotQuantity(param));
                return __removeAllotmentQuantity;
            }
        }

        private void RemoveAllotQuantity(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ROOMALLOTMENTQTYWITHDTLMAPPING");
            }
        }

        private void OnDeleteData(GetAllotmentHotelDtlResult pRecord) {
            RoomAllotmentQuantityDtlData.Remove(pRecord);
            IsDirty = true;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetAllotmentHotelDtlResult);
        }

        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetAllotmentHotelResult result = _oldAllotmentHotelResult;

                ActionAllotmentHotelSubRt actionResult = new ActionAllotmentHotelSubRt();
                actionResult.pAllotmentHotelResult = new SetAllotmentHotelResult {
                    RowID = result.RowID,
                    wHotelRid = result.wHotelRid,
                    wRoomRid = result.wRoomRid,
                    wIsSpecialDate = result.wIsSpecialDate,
                    wStartDate = result.wStartDt,
                    wEndDate = result.wEndDt,
                    wSeqNo = result.wSeqNo,
                    wStatus = 'A',
                    wCrtDt = DateTime.Now,
                    wCrtBy = base.UpdateUserRid ?? 0,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now
                };

                actionResult.pAllotmentHotelDtlResults = (new List<SetAllotmentHotelDtlResult>()).ToArray();

                ParamIn.bActionType = ActionType.DELETE;

                ActionAllotmentHotelRt _rt = new ActionAllotmentHotelRt();
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pResult = actionResult;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;

                ActionAllotHotelRp _rp = __repository.ActionAllotmentHotel(_rt, ParamIn.bActionType);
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

        private bool CompareRoomAllotmentQuantity() {
            char IsSpecialDate = IsSPeriod == true ? 'Y' : 'N';
            if (_oldAllotmentHotelResult.wEndDt != wEndDate)
                return true;
            else if (_oldAllotmentHotelResult.wHotelRid != HotelId)
                return true;
            else if (_oldAllotmentHotelResult.wIsSpecialDate != IsSpecialDate)
                return true;
            else if (_oldAllotmentHotelResult.wRoomRid != RoomAllotmentQuantityResultData.wRoomRid)
                return true;
            else if (wStartDate != null && _oldAllotmentHotelResult.wStartDt != wStartDate)
                return true;
            else if (_oldAllotmentHotelResult.wStatus != RoomAllotmentQuantityResultData.wStatus)
                return true;
            else if (_oldAllotmentHotelResult.wSeqNo != SequenceNo)
                return true;

            return false;
        }

        private List<SetAllotmentHotelDtlResult> LoadRoomAllotmentQuantityDtlLst(ObservableCollection<GetAllotmentHotelDtlResult> pResult) {
            List<SetAllotmentHotelDtlResult> _result = new List<SetAllotmentHotelDtlResult>();
            SetAllotmentHotelDtlResult _rt;
            if (pResult != null && pResult.Count > 0) {
                foreach (GetAllotmentHotelDtlResult item in pResult) {
                    _rt = new SetAllotmentHotelDtlResult();
                    _rt.wAllotmentGroupRid = item.wAllotmentGroupRid;
                    _rt.wSunQty = item.wSunQty;
                    _rt.wMonQty = item.wMonQty;
                    _rt.wTueQty = item.wTueQty;
                    _rt.wWedQty = item.wWedQty;
                    _rt.wThuQty = item.wThuQty;
                    _rt.wFriQty = item.wFriQty;
                    _rt.wSatQty = item.wSatQty;
                    _rt.wCrtDt = item.wCrtDt;
                    _rt.wCrtBy = item.wCrtBy;
                    _rt.wUpdBy = item.wUpdBy;
                    _rt.wUpdDt = item.wUpdDt;
                    _rt.wUpdDt = _rt.wCrtDt = DateTime.Now;
                    _result.Add(_rt);
                }
            }

            return _result;
        }

        private async void LoadHotelDropDown() {
            ObservableCollection<Option> _hotelLst = new ObservableCollection<Option>();
            _hotelLst.Add(new Option { Title = string.Empty, Key = "0" });
            GetHotelRt _rt = new GetHotelRt() {
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            };
            GetHotelRp _u = await __repository.GetHotelAsync(_rt);

            if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                foreach (GetHotel_MasterResult item in _u.wLst) {
                    _hotelLst.Add(new Option { Title = item.wHotelCode + " - " + item.wName, Key = item.RowID.ToString() });
                }
                HotelLst = new ObservableCollection<Option>(from i in _hotelLst orderby i.Title select i);
            }
            if (HotelLst != null && HotelLst.Count > 0 && HotelId > 0) {
                SelectedHotel = HotelLst.Where(obj => obj.Key == HotelId.ToString()).FirstOrDefault();
            }
        }

        private GetAllotmentHotelResult GetRecord() {
            GetAllotmentHotelRt _rt = new GetAllotmentHotelRt() {
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = 1000,
                bIp = LoginInfo.wCurrentIp
            };
            GetAllotmentHotelRp _u = __repository.GetAllotmentHotel(_rt);
            if (_u != null && _u.wLst.Length > 0) {
                return (_u.wLst.FirstOrDefault(Ra => Ra.wRoomRid == RoomId && Ra.wIsSpecialDate == 'Y' && Ra.wStatus == 'A' &&
                DateTime.Compare(Ra.wStartDt, (DateTime)wEndDate) <= 0 && DateTime.Compare((DateTime)Ra.wEndDt, (DateTime)wStartDate) >= 0
                && Ra.RowID != RoomAllotmentQuantityResultData.RowID));
            }
            return null;
        }

        private void LoadRoomDropDown() {
            if (HotelId > 0) {
                ObservableCollection<Option> _roomLst = new ObservableCollection<Option>();
                List<GetHotelRoom_MasterResult> _hotelRoomLst = new List<GetHotelRoom_MasterResult>();
                _roomLst.Add(new Option { Title = string.Empty, Key = "0" });
                GetHotelRoomRt _rt = new GetHotelRoomRt() {
                    pStatus = 'A',
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = 1,
                    bPageSize = 999,
                    bIp = LoginInfo.wCurrentIp
                };
                GetHotelRoomRp _u = __repository.GetHotelRoom(_rt);
                if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                    _hotelRoomLst = _u.wLst.Where(hr => hr.wHotelRid == HotelId).ToList();
                    foreach (GetHotelRoom_MasterResult item in _hotelRoomLst) {
                        _roomLst.Add(new Option { Title = item.wHotelEname + " - " + item.wName, Key = item.RowID.ToString() });
                    }
                    RoomLst = _roomLst;
                    if (RoomId > 0 && RoomLst != null && RoomLst.Count > 0)
                        SelectedHotelRoom = RoomLst.Where(obj => obj.Key == RoomId.ToString()).FirstOrDefault();
                }
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtn != null) {
                if (string.Equals(pFunctionCd, "ROOMALLOTMENTQTYWITHDTLMAPPING")) {
                    AddRoomAllotmentQuantityData(pRtn);
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private void AddRoomAllotmentQuantityData(ModelBase pRtn) {
            GetAllotmentHotelDtlResult result = pRtn.bData as GetAllotmentHotelDtlResult;

            if (RoomAllotmentQuantityDtlData == null)
                RoomAllotmentQuantityDtlData = new ObservableCollection<GetAllotmentHotelDtlResult>();

            RoomAllotmentQuantityDtlData.Add(result);
        }

        private void LoadRoomAllotmentQuantityDtl(long pAllotmentHotelRid) {
            GetAllotmentHotelDtlRt _rt = new GetAllotmentHotelDtlRt() {
                pwAllotmentHotelRid = pAllotmentHotelRid,
                bIp = LoginInfo.wCurrentIp
            };
            GetAllotmentHotelDtlRp _u = __repository.GetAllotmentHotelDtl(_rt);
            if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                RoomAllotmentQuantityDtlData = new ObservableCollection<GetAllotmentHotelDtlResult>(_u.wLst);
            }
        }

        #region Load Department

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return __departmentLst; }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }

        private void LoadDepartment() {
            DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCode);
        }
        #endregion

    }
}