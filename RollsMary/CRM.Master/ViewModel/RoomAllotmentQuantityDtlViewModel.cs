using CRM.Master.MasterService;
using CRM.Master.Provider;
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
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class RoomAllotmentQuantityDtlViewModel : ViewModelBase {
        #region CLEANUP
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
        #endregion

        #region PRIVATE FIELDS
        private IMasterRepository __repository;
        private GetAllotmentHotelResult __oldAllotmentHotelResult;
        private GetHotelRoom_MasterResult[] __hotelRoomLst;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel()); }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return __hotelLst; }
            set {
                Set(() => HotelLst, ref __hotelLst, value);
                this.HotelSuggestionProvider = new HotelSuggestionProvider(value);
            }
        }

        private HotelSuggestionProvider __hotelSuggestionProvider;
        public HotelSuggestionProvider HotelSuggestionProvider {
            get { return __hotelSuggestionProvider; }
            set { Set(() => HotelSuggestionProvider, ref __hotelSuggestionProvider, value); }
        }

        private ObservableCollection<Option> __RoomLst;
        public ObservableCollection<Option> RoomLst {
            get { return __RoomLst; }
            set {
                Set(() => RoomLst, ref __RoomLst, value);
                this.HotelroomProvider = new HotelRoomSuggestionProvider(value?.Select(item => new Option { Key = item.Key, Title = item.Title }).ToList());
            }
        }

        private HotelRoomSuggestionProvider __hotelroomProvider;
        public HotelRoomSuggestionProvider HotelroomProvider {
            get { return __hotelroomProvider; }
            set { Set(() => HotelroomProvider, ref __hotelroomProvider, value); }
        }

        private bool __IsShow;
        public bool IsShow {
            get { return __IsShow; }
            set { Set(() => IsShow, ref __IsShow, value); }
        }

        private bool __IsSPeriod;
        public bool IsSPeriod {
            get { return __IsSPeriod; }
            set {
                Set(() => IsSPeriod, ref __IsSPeriod, value);
                if (!value)
                    wEndDate = null;
            }
        }

        private DateTime? __wStartDate;
        public DateTime? wStartDate {
            get { return __wStartDate; }
            set { Set(() => wStartDate, ref __wStartDate, value); }
        }

        private DateTime? __wEndDate;
        public DateTime? wEndDate {
            get { return __wEndDate; }
            set { Set(() => wEndDate, ref __wEndDate, value); }
        }

        private long __hotelId;
        public long HotelId {
            get { return __hotelId; }
            set {
                Set(() => HotelId, ref __hotelId, value);
                RoomLst = LoadRoom(value);
                if (RoomLst?.Count > 0)
                    SelectedHotelRoom = RoomLst.FirstOrDefault(item => item.Key == RoomId.ToString());
            }
        }

        private long __roomId;
        public long RoomId {
            get { return __roomId; }
            set { Set(() => RoomId, ref __roomId, value); }
        }

        private int? __sequenceNo;
        public int? SequenceNo {
            get { return __sequenceNo; }
            set { Set(() => SequenceNo, ref __sequenceNo, value); }
        }

        private GetAllotmentHotelResult __RoomAllotmentQuantityResultData;
        public GetAllotmentHotelResult RoomAllotmentQuantityResultData {
            get { return __RoomAllotmentQuantityResultData; }
            set { Set(() => RoomAllotmentQuantityResultData, ref __RoomAllotmentQuantityResultData, value); }
        }

        private ObservableCollection<GetAllotmentHotelDtlResult> __RoomAllotmentQuantityDtlData;
        public ObservableCollection<GetAllotmentHotelDtlResult> RoomAllotmentQuantityDtlData {
            get { return __RoomAllotmentQuantityDtlData; }
            set { Set(() => RoomAllotmentQuantityDtlData, ref __RoomAllotmentQuantityDtlData, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set {
                Set(() => SelectedHotel, ref __selectedHotel, value);
                HotelId = value != null ? Convert.ToInt64(value.Key) : 0;
            }
        }
        private Option __selectedHotelRoom;
        public Option SelectedHotelRoom {
            get { return __selectedHotelRoom; }
            set {
                Set(() => SelectedHotelRoom, ref __selectedHotelRoom, value);
                RoomId = value != null ? Convert.ToInt64(value.Key) : 0;
            }
        }
        private string __hotelName;
        public string HotelName {
            get { return __hotelName; }
            set { Set(() => HotelName, ref __hotelName, value); }
        }

        private string __roomName;
        public string RoomName {
            get { return __roomName; }
            set { Set(() => RoomName, ref __roomName, value); }
        }

        private Option __selectedDepartment;
        public Option SelectedDepartment {
            get { return __selectedDepartment; }
            set {
                Set(() => SelectedDepartment, ref __selectedDepartment, value);
                RoomAllotmentQuantityResultData.wDepartment = value?.Key ?? string.Empty;
            }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return __departmentLst; }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }

        //正常日子 - create 後不可以中止/刪除/修改，下面的配額數量只可以新增，但不可以刪除/修改，user入錯時，只可以create 一條新record來覆蓋舊record
        //特別日子 - create 後不可以修改，但可以刪除，刪除後要用回正常日子的房額
        private bool __isEditable = true;
        public bool IsEditable {
            get { return __isEditable; }
            set { Set(() => IsEditable, ref __isEditable, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __addRoomAllotmentQtyWithDtlMappingCmd;
        public ICommand AddRoomAllotmentQtyWithDtlMappingCmd {
            get { return __addRoomAllotmentQtyWithDtlMappingCmd ?? (__addRoomAllotmentQtyWithDtlMappingCmd = new RelayCommand(() => AddRoomAllotmentQtyWithDtlMapping())); }
        }

        private ICommand __removeAllotmentQuantity;
        public ICommand RemoveAllotmentQuantity {
            get { return __removeAllotmentQuantity ?? (__removeAllotmentQuantity = new RelayCommand<object>((param) => RemoveAllotQuantity(param))); }
        }
        #endregion

        #region Contructor
        public RoomAllotmentQuantityDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;

            __oldAllotmentHotelResult = new GetAllotmentHotelResult();
            RoomAllotmentQuantityResultData = new GetAllotmentHotelResult() { wStatus = (char)Status.Active };
        }
        #endregion

        #region OVERRIDE

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMALLOTMENTQTYDTL;
            ModuleTitle = "ROOMALLOTMENTQTYDTL";
            TitleName = Lang.typeROOMALLOTMENTQUANTITYDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            var result = ParamIn.bData as GetAllotmentHotelResult;

            await this.LoadDropdownData();
            await this.LoadRoomAllotmentQuantityDtlLst(result?.RowID ?? 0);

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                var record = ParamIn.bData as ObservableCollection<GetAllotmentHotelResult>;
                int seqNo = record?.Count > 0 ? record.Max(item => item.wSeqNo) + 1 : 1;
                SequenceNo = seqNo;
                RoomAllotmentQuantityResultData.wSeqNo = seqNo;
                RoomAllotmentQuantityResultData.wStatus = 'A';
                __oldAllotmentHotelResult.wStatus = 'A';
                __oldAllotmentHotelResult.wSeqNo = seqNo;
                __oldAllotmentHotelResult.wIsSpecialDate = 'N';
                wStartDate = DateTime.Now;
                wEndDate = DateTime.Now;
                // Do not show the first element by default.
                if (DepartmentLst?.Count > 0)
                    SelectedDepartment = DepartmentLst.FirstOrDefault(item => item.Key == LoginInfo.wDept) ?? DepartmentLst[0];
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                IsEditable = false;

                __oldAllotmentHotelResult = result;
                if (result != null) {
                    if (result.wStatus == (char)Status.Terminate) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }

                    if (result.wIsSpecialDate != 'Y')
                        __oldAllotmentHotelResult.wEndDt = null;

                    RoomAllotmentQuantityResultData.RowID = result.RowID;
                    RoomAllotmentQuantityResultData.wHotelRid = HotelId = result.wHotelRid;
                    RoomAllotmentQuantityResultData.wRoomRid = RoomId = result.wRoomRid;
                    RoomAllotmentQuantityResultData.wIsSpecialDate = result.wIsSpecialDate;
                    RoomAllotmentQuantityResultData.wSeqNo = result.wSeqNo;
                    RoomAllotmentQuantityResultData.wDepartment = result.wDepartment;
                    wStartDate = result.wStartDt;
                    wEndDate = result.wEndDt;
                    SequenceNo = result.wSeqNo;
                    RoomAllotmentQuantityResultData.wStatus = result.wStatus;

                    UcUpdatedbyVM.wUpdByCName = result.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = result.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = result.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = result.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                    IsSPeriod = RoomAllotmentQuantityResultData.wIsSpecialDate == 'Y';

                    // Do not show the first element by default.
                    if (DepartmentLst?.Count > 0)
                        SelectedDepartment = DepartmentLst.FirstOrDefault(item => item.Key == RoomAllotmentQuantityResultData.wDepartment);

                    if (HotelId > 0 && HotelLst?.Count > 0)
                        SelectedHotel = HotelLst.FirstOrDefault(item => item.Key == HotelId.ToString());

                    Set_CommandEnable(CommandLst.ResetCommand, false);
                }
            }

            RoomAllotmentQuantityResultData.wCrtDt = DateTime.Now;
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(RoomAllotmentQuantityResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(RoomAllotmentQuantityResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));

            base.Preload();

            this.IsDirty = false;
            this.IsInitState = true;
            this.IsBusy = false;
        }

        public override void Run_DelCommand() {
            try {
                this.IsBusy = true;

                var result = __oldAllotmentHotelResult;
                var actionResult = new ActionAllotmentHotelSubRt();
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

                var _rt = new ActionAllotmentHotelRt {
                    bIp = LoginInfo.wCurrentIp,
                    pResult = actionResult,
                    bActionType = ParamIn.bActionType.ToString().ToCharArray()[0],
                    bMainCompNo = LoginInfo.wCompMainNo
                };

                var _rp = __repository.ActionAllotmentHotel(_rt, ParamIn.bActionType);
                if (_rp?.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Room Allotment Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "RoomAllotment Delete", ex.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        public override void Run_ResetCommand() {
            RoomAllotmentQuantityResultData = new GetAllotmentHotelResult();
            base.Run_ResetCommand();
        }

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
            } else if (RoomAllotmentQuantityResultData.wStatus == '\0') {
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

        public override async void Run_SaveCommand() {
            try {
                this.IsBusy = true;

                RoomAllotmentQuantityResultData.wStartDt = (DateTime)wStartDate;
                if (wEndDate != null)
                    RoomAllotmentQuantityResultData.wEndDt = (DateTime)wEndDate;

                RoomAllotmentQuantityResultData.wHotelRid = HotelId;
                RoomAllotmentQuantityResultData.wRoomRid = RoomId;
                RoomAllotmentQuantityResultData.wIsSpecialDate = IsSPeriod ? 'Y' : 'N';

                var actionResult = new ActionAllotmentHotelSubRt();
                actionResult.pAllotmentHotelResult = new SetAllotmentHotelResult {
                    RowID = RoomAllotmentQuantityResultData.RowID,
                    wHotelRid = RoomAllotmentQuantityResultData.wHotelRid,
                    wRoomRid = RoomAllotmentQuantityResultData.wRoomRid,
                    wIsSpecialDate = RoomAllotmentQuantityResultData.wIsSpecialDate,
                    wStartDate = RoomAllotmentQuantityResultData.wStartDt,
                    wEndDate = RoomAllotmentQuantityResultData.wEndDt,
                    wSeqNo = (int)SequenceNo,
                    wStatus = RoomAllotmentQuantityResultData.wStatus,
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

                var _rt = new ActionAllotmentHotelRt {
                    bIp = LoginInfo.wCurrentIp,
                    pResult = actionResult,
                    bActionType = ParamIn.bActionType.ToString().ToCharArray()[0],
                    bMainCompNo = LoginInfo.wCompMainNo
                };

                var _rp = await Task.Factory.StartNew(() => __repository.ActionAllotmentHotel(_rt, ParamIn.bActionType));
                if (_rp?.msg != "OK") {
                    if (_rp.ErrCode.HasValue && _rp.ErrCode == 50000)
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Room Allotment Details", ParamIn.bActionType.ToString(), string.Format(Lang.global_RoomAllotmentQuantityUpdateMsg, _rp.msg)));
                    else
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Room Allotment Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    if (_rp.wAllotmentHotelRid > 0) {
                        RoomAllotmentQuantityResultData.RowID = _rp.wAllotmentHotelRid;
                    }

                    IsEditable = false;

                    ParamIn.bActionType = ActionType.UPDATE;
                    Set_ViewModel();
                    __oldAllotmentHotelResult = RoomAllotmentQuantityResultData;
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Room Allotment Quantity ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                this.IsBusy = false;
            }

            base.Run_SaveCommand();
        }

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

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetAllotmentHotelDtlResult);
        }
        #endregion

        #region ASYNC CALLS

        private async Task LoadDropdownData() {
            try {
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _departmentLst = null;
                ObservableCollection<Option> _hotelLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _statusLst = this.LoadStatus(),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _hotelLst = this.LoadHotel(),
                        () => this.LoadRoom(0));
                });

                StatusLst = _statusLst;
                DepartmentLst = _departmentLst;
                HotelLst = _hotelLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wRoomAllotmentQuantity, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private ObservableCollection<Option> LoadStatus() {
            return Helper.Utils.GetLookupList("COMMON_STATUS");
        }

        private ObservableCollection<Option> LoadDepartment() {
            return new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCode);
        }

        private ObservableCollection<Option> LoadHotel() {
            var _hotelLst = new List<Option>() { new Option { Title = string.Empty, Key = "0" } };

            var _rt = new GetHotelRt() {
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetHotel(_rt);
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                _hotelLst.AddRange(_rp.wLst.Select(item => new Option { Title = item.wHotelCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return new ObservableCollection<Option>(_hotelLst.OrderBy(item => item.Title));
        }

        private ObservableCollection<Option> LoadRoom(long pHotelRid) {
            if (this.__hotelRoomLst?.Any() != true) {
                var _rt = new GetHotelRoomRt() {
                    pStatus = 'A',
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = __repository.GetHotelRoom(_rt);
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                    this.__hotelRoomLst = _rp.wLst;
            }

            var _roomLst = new ObservableCollection<Option> { new Option() { Title = string.Empty, Key = "0" } };
            if (pHotelRid > 0 && this.__hotelRoomLst?.Length > 0)
                _roomLst.AddRange(this.__hotelRoomLst.Where(hr => hr.wHotelRid == pHotelRid).Select(item => new Option { Title = item.wHotelEname + " - " + item.wName, Key = item.RowID.ToString() }));

            return _roomLst;
        }

        private async Task LoadRoomAllotmentQuantityDtlLst(long pAllotmentHotelRid) {
            var _rt = new GetAllotmentHotelDtlRt() {
                pwAllotmentHotelRid = pAllotmentHotelRid,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Factory.StartNew(() => pAllotmentHotelRid <= 0 ? null : __repository.GetAllotmentHotelDtl(_rt));
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                RoomAllotmentQuantityDtlData = new ObservableCollection<GetAllotmentHotelDtlResult>(_rp.wLst);
        }

        private GetAllotmentHotelResult GetRecord() {
            var _rt = new GetAllotmentHotelRt() {
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = int.MaxValue,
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
        #endregion

        #region PRIVATE FUNTIONS
        private void AddRoomAllotmentQtyWithDtlMapping() {
            if (RoomAllotmentQuantityResultData.RowID > 0) {
                ModelBase _param = new ModelBase() { bData = RoomAllotmentQuantityDtlData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ROOMALLOTMENTQTYWITHDTLMAPPING };
                IsDirty = CreatePopup(typeof(RoomAllotmentQtyWithDtlMappingView), "", _param, true, ActionType.INSERT);
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveRoomAllotmentFirst);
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

        private bool CompareRoomAllotmentQuantity() {
            char IsSpecialDate = IsSPeriod == true ? 'Y' : 'N';
            if (__oldAllotmentHotelResult.wEndDt != wEndDate)
                return true;
            else if (__oldAllotmentHotelResult.wHotelRid != HotelId)
                return true;
            else if (__oldAllotmentHotelResult.wIsSpecialDate != IsSpecialDate)
                return true;
            else if (__oldAllotmentHotelResult.wRoomRid != RoomAllotmentQuantityResultData.wRoomRid)
                return true;
            else if (wStartDate != null && __oldAllotmentHotelResult.wStartDt != wStartDate)
                return true;
            else if (__oldAllotmentHotelResult.wStatus != RoomAllotmentQuantityResultData.wStatus)
                return true;
            else if (__oldAllotmentHotelResult.wSeqNo != SequenceNo)
                return true;

            return false;
        }

        private List<SetAllotmentHotelDtlResult> LoadRoomAllotmentQuantityDtlLst(IList<GetAllotmentHotelDtlResult> pResult) {
            var list = new List<SetAllotmentHotelDtlResult>();
            if (pResult?.Count > 0) {
                list.AddRange(pResult.Select(item => new SetAllotmentHotelDtlResult {
                    wAllotmentGroupRid = item.wAllotmentGroupRid,
                    wSunQty = item.wSunQty,
                    wMonQty = item.wMonQty,
                    wTueQty = item.wTueQty,
                    wWedQty = item.wWedQty,
                    wThuQty = item.wThuQty,
                    wFriQty = item.wFriQty,
                    wSatQty = item.wSatQty,
                    wCrtDt = item.wCrtDt,
                    wCrtBy = item.wCrtBy,
                    wUpdBy = item.wUpdBy,
                    wUpdDt = item.wUpdDt
                }));
            }

            return list;
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtn != null && pFunctionCd == "ROOMALLOTMENTQTYWITHDTLMAPPING")
                AddRoomAllotmentQuantityData(pRtn);

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private void AddRoomAllotmentQuantityData(ModelBase pRtn) {
            if (RoomAllotmentQuantityDtlData == null)
                RoomAllotmentQuantityDtlData = new ObservableCollection<GetAllotmentHotelDtlResult>();

            var result = pRtn.bData as GetAllotmentHotelDtlResult;
            if (result != null)
                RoomAllotmentQuantityDtlData.Add(result);
        }
        #endregion
    }
}