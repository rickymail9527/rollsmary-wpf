using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    public class HotelRoomNameSettingDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            __ucUpdatedbyVM?.Cleanup();

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelRoomNameSettingDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE FIELDS
        private IMasterRepository __repository;

        private GetHotelRoom_MasterResult __oldHotelRoomResult = new GetHotelRoom_MasterResult();
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel()); }
        }

        private GetHotelRoom_MasterResult __hotelRoomResult;
        public GetHotelRoom_MasterResult HotelRoomResult {
            get { return __hotelRoomResult ?? (__hotelRoomResult = new GetHotelRoom_MasterResult { wStatus = 'A' }); }
            set { Set(() => HotelRoomResult, ref __hotelRoomResult, value); }
        }

        private ReadOnlyObservableCollection<Option> __hotelLst;
        public ReadOnlyObservableCollection<Option> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        private ReadOnlyObservableCollection<Option> __statusLst;
        public ReadOnlyObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set {
                Set(() => SelectedHotel, ref __selectedHotel, value);
                HotelRoomResult.wHotelRid = (value?.Key).TryParse<long>();
            }
        }

        private string __hotelName;
        public string HotelName {
            get { return __hotelName; }
            set { Set(() => HotelName, ref __hotelName, value); }
        }

        private ReadOnlyObservableCollection<Option> __bedTypeLst;
        public ReadOnlyObservableCollection<Option> BedTypeLst {
            get { return __bedTypeLst; }
            set { Set(() => BedTypeLst, ref __bedTypeLst, value); }
        }

        private ReadOnlyObservableCollection<Option> __refundLst;
        public ReadOnlyObservableCollection<Option> RefundLst {
            get { return __refundLst; }
            set { Set(() => RefundLst, ref __refundLst, value); }
        }

        private ReadOnlyObservableCollection<Option> __YNLst;
        public ReadOnlyObservableCollection<Option> YNLst {
            get { return __YNLst; }
            set { Set(() => YNLst, ref __YNLst, value); }
        }

        private ReadOnlyObservableCollection<Option> __breakfastTypeLst;
        public ReadOnlyObservableCollection<Option> BreakfastTypeLst {
            get { return __breakfastTypeLst; }
            set { Set(() => BreakfastTypeLst, ref __breakfastTypeLst, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public HotelRoomNameSettingDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.HOTELROOMNAMESETTINGDTL;
            ModuleTitle = "HOTELROOMNAMESETTINGDTL";
            TitleName = Lang.typeHOTELROOMNAMESETTINGDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.INSERT) {
                var _lst = ParamIn.bData as ObservableCollection<GetHotelRoom_MasterResult>;
                HotelRoomResult.wSeqNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;
                HotelRoomResult.wCanExtBedType = 'N';
                HotelRoomResult.wBreakfastType = "NOT AVAILABLE";
                HotelRoomResult.wIsSunTrip = 'N';
                HotelRoomResult.wIsMinibarLock = 'Y';

                __oldHotelRoomResult.wStatus = HotelRoomResult.wStatus;
                __oldHotelRoomResult.wSeqNo = HotelRoomResult.wSeqNo;
                __oldHotelRoomResult.wCanExtBedType = 'N';
                __oldHotelRoomResult.wBreakfastType = "NOT AVAILABLE";
                __oldHotelRoomResult.wIsSunTrip = 'N';
                __oldHotelRoomResult.wIsMinibarLock = 'Y';
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                var _hotelRoomResult = __oldHotelRoomResult = ParamIn.bData as GetHotelRoom_MasterResult;

                if (_hotelRoomResult != null) {
                    HotelRoomResult.RowID = _hotelRoomResult.RowID;
                    HotelRoomResult.wHotelRid = _hotelRoomResult.wHotelRid;
                    HotelRoomResult.wHotelEname = _hotelRoomResult.wHotelEname;
                    HotelRoomResult.wName = _hotelRoomResult.wName;
                    HotelRoomResult.wEname = _hotelRoomResult.wEname;
                    HotelRoomResult.wJname = _hotelRoomResult.wJname;
                    HotelRoomResult.wThname = _hotelRoomResult.wThname;
                    HotelRoomResult.wKname = _hotelRoomResult.wKname;
                    HotelRoomResult.wRoomCode = _hotelRoomResult.wRoomCode;
                    HotelRoomResult.wRemarks = _hotelRoomResult.wRemarks;
                    HotelRoomResult.wSeqNo = _hotelRoomResult.wSeqNo;
                    HotelRoomResult.wStatus = _hotelRoomResult.wStatus;
                    HotelRoomResult.wMaxPeopleQty = _hotelRoomResult.wMaxPeopleQty;
                    HotelRoomResult.wCanExtBedType = _hotelRoomResult.wCanExtBedType;
                    HotelRoomResult.wBedType = _hotelRoomResult.wBedType;
                    HotelRoomResult.wBreakfastType = _hotelRoomResult.wBreakfastType;
                    HotelRoomResult.wCRoomIntroduction = _hotelRoomResult.wCRoomIntroduction;
                    HotelRoomResult.wERoomIntroduction = _hotelRoomResult.wERoomIntroduction;
                    HotelRoomResult.wCRoomDescription = _hotelRoomResult.wCRoomDescription;
                    HotelRoomResult.wERoomDescription = _hotelRoomResult.wERoomDescription;
                    HotelRoomResult.wCRoomCondition = _hotelRoomResult.wCRoomCondition;
                    HotelRoomResult.wERoomCondition = _hotelRoomResult.wERoomCondition;
                    HotelRoomResult.wIsSunTrip = _hotelRoomResult.wIsSunTrip;
                    HotelRoomResult.wRoomQtyOfPerID = _hotelRoomResult.wRoomQtyOfPerID;
                    HotelRoomResult.wRoomArea = _hotelRoomResult.wRoomArea;
                    HotelRoomResult.wAllOpenDeposit = _hotelRoomResult.wAllOpenDeposit;
                    HotelRoomResult.wAllLockDeposit = _hotelRoomResult.wAllLockDeposit;
                    HotelRoomResult.wIsMinibarFree = _hotelRoomResult.wIsMinibarFree;
                    HotelRoomResult.wIsMinibarLock = _hotelRoomResult.wIsMinibarLock;
                    HotelRoomResult.wIsSmoking = _hotelRoomResult.wIsSmoking;
                    HotelRoomResult.wIsNoSmoking = _hotelRoomResult.wIsNoSmoking;
                    HotelRoomResult.wIsLongRoom = _hotelRoomResult.wIsLongRoom;

                    UcUpdatedbyVM.wUpdByCName = _hotelRoomResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _hotelRoomResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _hotelRoomResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _hotelRoomResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                }
            }

            SelectedHotel = HotelLst.FirstOrDefault(item => item.Key == HotelRoomResult?.wHotelRid.ToString());

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "A", "P" }.Contains(HotelRoomResult.wStatus.ToString().ToUpper()));

            this.IsBusy = false;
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

            if (HotelRoomResult.wHotelRid.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRoom, " " + Lang.wHotelName)));
                return false;
            } else if (string.IsNullOrWhiteSpace(HotelRoomResult.wRoomCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRoom, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrWhiteSpace(HotelRoomResult.wName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wRoomName));
                return false;
            } else if (HotelRoomResult.wSeqNo <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRoom, " " + Lang.wSeqNo)));
                return false;
            } else if (string.IsNullOrWhiteSpace(HotelRoomResult.wBedType)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtBedType));
                return false;
            } else if (string.IsNullOrWhiteSpace(HotelRoomResult.wBreakfastType)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtBreakfastType));
                return false;
            } else if (HotelRoomResult.wMaxPeopleQty <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgErrMinLargerThanMax, Lang.wMaxPeopleQty, 0));
                return false;
            } else if (HotelRoomResult.wRoomQtyOfPerID <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgErrMinLargerThanMax, Lang.wRoomQtyOfPerID, 0));
                return false;
            } else if (HotelRoomResult.wRoomArea < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgErrMinLargerThanMax, Lang.wRoomArea, 0));
                return false;
            } else if (HotelRoomResult.wAllOpenDeposit < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgErrMinLargerThanMax, Lang.wAllOpenDeposit, 0));
                return false;
            } else if (HotelRoomResult.wAllLockDeposit < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgErrMinLargerThanMax, Lang.wAllLockDeposit, 0));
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

                    var _result = new SetHotelRoomResult {
                        RowID = HotelRoomResult.RowID,
                        wHotelRid = HotelRoomResult.wHotelRid,
                        wCode = HotelRoomResult.wRoomCode,
                        wName = HotelRoomResult.wName,
                        wEname = HotelRoomResult.wEname.IsNull(string.Empty),
                        wJname = HotelRoomResult.wJname.IsNull(string.Empty),
                        wThname = HotelRoomResult.wThname.IsNull(string.Empty),
                        wKname = HotelRoomResult.wKname.IsNull(string.Empty),
                        wRemarks = HotelRoomResult.wRemarks.IsNull(string.Empty),
                        wMaxPeopleQty = HotelRoomResult.wMaxPeopleQty,
                        wIsSunTrip = HotelRoomResult.wIsSunTrip == 'Y' ? 'Y' : 'N',
                        wCanExtBedType = HotelRoomResult.wCanExtBedType == 'Y' ? 'Y' : 'N',
                        wBedType = HotelRoomResult.wBedType.IsNull(string.Empty),
                        wBreakfastType = HotelRoomResult.wBreakfastType.IsNull(string.Empty),
                        wCRoomIntroduction = HotelRoomResult.wCRoomIntroduction.IsNull(string.Empty),
                        wERoomIntroduction = HotelRoomResult.wERoomIntroduction.IsNull(string.Empty),
                        wCRoomDescription = HotelRoomResult.wCRoomDescription.IsNull(string.Empty),
                        wERoomDescription = HotelRoomResult.wERoomDescription.IsNull(string.Empty),
                        wCRoomCondition = HotelRoomResult.wCRoomCondition.IsNull(string.Empty),
                        wERoomCondition = HotelRoomResult.wERoomCondition.IsNull(string.Empty),
                        wRoomQtyOfPerID = HotelRoomResult.wRoomQtyOfPerID,
                        wRoomArea = HotelRoomResult.wRoomArea,
                        wAllOpenDeposit = HotelRoomResult.wAllOpenDeposit,
                        wAllLockDeposit = HotelRoomResult.wAllLockDeposit,
                        wIsMinibarFree = HotelRoomResult.wIsMinibarFree == 'Y' ? 'Y' : 'N',
                        wIsMinibarLock = HotelRoomResult.wIsMinibarLock == 'Y' ? 'Y' : 'N',
                        wIsSmoking = HotelRoomResult.wIsSmoking == 'Y' ? 'Y' : 'N',
                        wIsNoSmoking = HotelRoomResult.wIsNoSmoking == 'Y' ? 'Y' : 'N',
                        wIsLongRoom = HotelRoomResult.wIsLongRoom == 'Y' ? 'Y' : 'N',
                        wSeqNo = HotelRoomResult.wSeqNo,
                        wStatus = HotelRoomResult.wStatus,
                        wCrtBy = pUpdBy,
                        wCrtDt = DateTime.Now,
                        wUpdBy = pUpdBy,
                        wUpdDt = DateTime.Now,
                    };

                    var _rt = new SetHotelRoomRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] { _result };

                    var _rp = await Task.Run(() => __repository.SetHotelRoom(_rt, ParamIn.bActionType));

                    if (_rp?.msg == "OK") {
                        Run_CloseCommand();
                    } else {
                        if (_rp != null)
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Room Setting", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Room Setting", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }

                base.Run_SaveCommand();
            }
        }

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

        public override async void Run_DelCommand() {
            if (!this.IsBusy && __oldHotelRoomResult != null) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _result = new SetHotelRoomResult {
                        RowID = __oldHotelRoomResult.RowID,
                        wUpdBy = pUpdBy,
                        wStatus = 'T',
                    };

                    var rt = new SetHotelRoomRt {
                        bActionType = 'D',
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    rt.pLst = new[] { _result };

                    var _rp = await Task.Run(() => __repository.SetHotelRoom(rt, ActionType.DELETE));

                    if (_rp?.msg == "OK") {
                        base.Run_DelCommand();
                        base.Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Hotel Room Setting Delete", _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Hotel Room Setting Delete", e.Message));
                }
            }
        }
        #endregion

        private async Task LoadDropDownData() {
            try {
                ReadOnlyObservableCollection<Option> _hotelLst = null;
                ReadOnlyObservableCollection<Option> _statusLst = null;
                ReadOnlyObservableCollection<Option> _bedTypeLst = null;
                ReadOnlyObservableCollection<Option> _refundLst = null;
                ReadOnlyObservableCollection<Option> _YNLst = null;
                ReadOnlyObservableCollection<Option> _breakfastTypeLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _hotelLst = this.LoadHotel(),
                        () => _statusLst = new ReadOnlyObservableCollection<Option>(Helper.Utils.GetLookupList("COMMON_STATUS")),
                        () => _breakfastTypeLst = new ReadOnlyObservableCollection<Option>(Helper.Utils.GetLookupList("BREAKFAST_TYPE", false, "", false)),
                        () => _bedTypeLst = Helper.OptionLst.BedTypeLst.Get(),
                        () => _refundLst = this.LoadRefundLst(),
                        () => _YNLst = this.LoadYNLst());
                });

                HotelLst = _hotelLst;
                StatusLst = _statusLst;
                BedTypeLst = _bedTypeLst;
                RefundLst = _refundLst;
                YNLst = _YNLst;
                BreakfastTypeLst = _breakfastTypeLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            }
        }

        private ReadOnlyObservableCollection<Option> LoadHotel() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "" } };

            var _rt = new GetHotelRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetHotel(_rt);

            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = item.wHotelCode + " - " + item.wName, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }).OrderBy(item => item.Title));

            return new ReadOnlyObservableCollection<Option>(_lst);
        }

        private ReadOnlyObservableCollection<Option> LoadRefundLst() {
            return new ReadOnlyObservableCollection<Option>(new ObservableCollection<Option> {
                new Option { Key = "Y", Title = "Y -" + Lang.txtCan },
                new Option { Key = "N", Title = "N - " +Lang.txtCannot }
            });
        }

        private ReadOnlyObservableCollection<Option> LoadYNLst() {
            return new ReadOnlyObservableCollection<Option>(new ObservableCollection<Option> {
                new Option { Key = "Y", Title = "Y - " + Lang.global_txtYes },
                new Option { Key = "N", Title = "N - " + Lang.global_txtNo }
            });
        }

        private bool CompareHotelRoomSetting() {
            if (__oldHotelRoomResult.wRoomCode != HotelRoomResult.wRoomCode)
                return true;
            else if (__oldHotelRoomResult.wEname != HotelRoomResult.wEname)
                return true;
            else if (__oldHotelRoomResult.wHotelRid != HotelRoomResult.wHotelRid)
                return true;
            else if (__oldHotelRoomResult.wName != HotelRoomResult.wName)
                return true;
            else if (__oldHotelRoomResult.wJname != HotelRoomResult.wJname)
                return true;
            else if (__oldHotelRoomResult.wKname != HotelRoomResult.wKname)
                return true;
            else if (__oldHotelRoomResult.wStatus != HotelRoomResult.wStatus)
                return true;
            else if (__oldHotelRoomResult.wThname != HotelRoomResult.wThname)
                return true;

            return false;
        }
    }
}