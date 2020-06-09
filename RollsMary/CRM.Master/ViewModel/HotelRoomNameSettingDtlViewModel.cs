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
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelRoomNameSettingDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel()); }
        }

        private GetHotelRoomLstResult __oldHotelRoomResult = new GetHotelRoomLstResult { wStatus = 'A' };
        private GetHotelRoomLstResult __hotelRoomResult;
        public GetHotelRoomLstResult HotelRoomResult {
            get { return __hotelRoomResult ?? (__hotelRoomResult = new GetHotelRoomLstResult { wStatus = 'A' }); }
            set { Set(() => HotelRoomResult, ref __hotelRoomResult, value); }
        }

        private ReadOnlyObservableCollection<Option> __hotelLst;
        public ReadOnlyObservableCollection<Option> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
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

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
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
                var _lst = ParamIn.bData as ObservableCollection<GetHotelRoomLstResult>;
                HotelRoomResult.wSeqNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;
                HotelRoomResult.wCanExtBedType = 'N';
                HotelRoomResult.wBreakfastType = "NOT AVAILABLE";
                HotelRoomResult.wIsSunTrip = 'N';
                HotelRoomResult.wIsMinibarLock = 'Y';

                __oldHotelRoomResult.wStatus = HotelRoomResult.wStatus;
                __oldHotelRoomResult.wSeqNo = HotelRoomResult.wSeqNo;
                __oldHotelRoomResult.wCanExtBedType = HotelRoomResult.wCanExtBedType;
                __oldHotelRoomResult.wBreakfastType = HotelRoomResult.wBreakfastType;
                __oldHotelRoomResult.wIsSunTrip = HotelRoomResult.wIsSunTrip;
                __oldHotelRoomResult.wIsMinibarLock = HotelRoomResult.wIsMinibarLock;
            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                __oldHotelRoomResult = ParamIn.bData as GetHotelRoomLstResult;

                if (__oldHotelRoomResult != null) {
                    HotelRoomResult.RowID = __oldHotelRoomResult.RowID;
                    HotelRoomResult.wHotelRid = __oldHotelRoomResult.wHotelRid;
                    HotelRoomResult.wHotelEname = __oldHotelRoomResult.wHotelEname;
                    HotelRoomResult.wName = __oldHotelRoomResult.wName;
                    HotelRoomResult.wEname = __oldHotelRoomResult.wEname;
                    HotelRoomResult.wJname = __oldHotelRoomResult.wJname;
                    HotelRoomResult.wThname = __oldHotelRoomResult.wThname;
                    HotelRoomResult.wKname = __oldHotelRoomResult.wKname;
                    HotelRoomResult.wRoomCode = __oldHotelRoomResult.wRoomCode;
                    HotelRoomResult.wRemarks = __oldHotelRoomResult.wRemarks;
                    HotelRoomResult.wSeqNo = __oldHotelRoomResult.wSeqNo;
                    HotelRoomResult.wStatus = __oldHotelRoomResult.wStatus;
                    HotelRoomResult.wMaxPeopleQty = __oldHotelRoomResult.wMaxPeopleQty;
                    HotelRoomResult.wCanExtBedType = __oldHotelRoomResult.wCanExtBedType;
                    HotelRoomResult.wBedType = __oldHotelRoomResult.wBedType;
                    HotelRoomResult.wBreakfastType = __oldHotelRoomResult.wBreakfastType;
                    HotelRoomResult.wCRoomIntroduction = __oldHotelRoomResult.wCRoomIntroduction;
                    HotelRoomResult.wERoomIntroduction = __oldHotelRoomResult.wERoomIntroduction;
                    HotelRoomResult.wCRoomDescription = __oldHotelRoomResult.wCRoomDescription;
                    HotelRoomResult.wERoomDescription = __oldHotelRoomResult.wERoomDescription;
                    HotelRoomResult.wCRoomCondition = __oldHotelRoomResult.wCRoomCondition;
                    HotelRoomResult.wERoomCondition = __oldHotelRoomResult.wERoomCondition;
                    HotelRoomResult.wIsSunTrip = __oldHotelRoomResult.wIsSunTrip;
                    HotelRoomResult.wRoomArea = __oldHotelRoomResult.wRoomArea;
                    HotelRoomResult.wAllOpenDeposit = __oldHotelRoomResult.wAllOpenDeposit;
                    HotelRoomResult.wAllLockDeposit = __oldHotelRoomResult.wAllLockDeposit;
                    HotelRoomResult.wIsMinibarFree = __oldHotelRoomResult.wIsMinibarFree;
                    HotelRoomResult.wIsMinibarLock = __oldHotelRoomResult.wIsMinibarLock;
                    HotelRoomResult.wIsSmoking = __oldHotelRoomResult.wIsSmoking;
                    HotelRoomResult.wIsNoSmoking = __oldHotelRoomResult.wIsNoSmoking;
                    HotelRoomResult.wIsLongRoom = __oldHotelRoomResult.wIsLongRoom;

                    UcUpdatedbyVM.IsShow = true;
                    UcUpdatedbyVM.wCreateDate = __oldHotelRoomResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = __oldHotelRoomResult.wCreatedByCName;
                    UcUpdatedbyVM.wUpdDt = __oldHotelRoomResult.wUpdDt;
                    UcUpdatedbyVM.wUpdByCName = __oldHotelRoomResult.wUpdByCName;

                    this.IsActive = __oldHotelRoomResult.wStatus == 'A';

                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            SelectedHotel = HotelLst.FirstOrDefault(item => item.Key == HotelRoomResult?.wHotelRid.ToString());

            this.IsBusy = false;
        }

        public override bool Before_SaveCommand() {
            //酒店名稱
            if (SelectedHotel == null && !string.IsNullOrWhiteSpace(HotelName)) {
                SelectedHotel = HotelLst.FirstOrDefault(item => item.Title == HotelName);
                if (SelectedHotel == null) {
                    HotelName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wHotelName)));
                    return false;
                }
            }

            if (HotelRoomResult.wHotelRid <= 0) {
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

                    var _rt = new SetHotelRoomRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetHotelRoomResult {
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
                            wUpdBy = pUpdBy,
                            wUpdDt = DateTime.Now,
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetHotelRoom(_rt, ParamIn.bActionType));
                    if (_rp?.msg == "OK") {
                        Run_CloseCommand();
                    } else {
                        if (_rp != null)
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Room", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Room", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }

                base.Run_SaveCommand();
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareHotelRoomDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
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
                        () => _hotelLst = this.LoadHotelLst(),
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

        private ReadOnlyObservableCollection<Option> LoadHotelLst() {
            var _rt = new GetHotelLstRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetHotelLst(_rt);
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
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

        private bool CompareHotelRoomDtl() {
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