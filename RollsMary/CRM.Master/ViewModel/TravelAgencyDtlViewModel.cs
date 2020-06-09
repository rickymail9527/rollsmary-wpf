using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    public class TravelAgencyDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TravelAgencyDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel { IsShow = false }); }
        }

        private GetTravelAgencyLstResult __oldTravelAgencyResult = new GetTravelAgencyLstResult { wStatus = 'A', wSeqNo = 1 };
        private GetTravelAgencyLstResult __travelAgencyResult;
        public GetTravelAgencyLstResult TravelAgencyResult {
            get { return __travelAgencyResult ?? (__travelAgencyResult = new GetTravelAgencyLstResult { wStatus = 'A', wSeqNo = 1 }); }
            set { Set(() => TravelAgencyResult, ref __travelAgencyResult, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private bool __isHotel;
        public bool IsHotel {
            get { return __isHotel; }
            set { Set(() => IsHotel, ref __isHotel, value); }
        }

        private bool __isAir;
        public bool IsAir {
            get { return __isAir; }
            set { Set(() => IsAir, ref __isAir, value); }
        }

        private bool __isShow;
        public bool IsShow {
            get { return __isShow; }
            set { Set(() => IsShow, ref __isShow, value); }
        }

        private bool __isTourGuide;
        public bool IsTourGuide {
            get { return __isTourGuide; }
            set { Set(() => IsTourGuide, ref __isTourGuide, value); }
        }

        private bool __isLeading;
        public bool IsLeading {
            get { return __isLeading; }
            set { Set(() => IsLeading, ref __isLeading, value); }
        }

        private bool __isPickup;
        public bool IsPickup {
            get { return __isPickup; }
            set { Set(() => IsPickup, ref __isPickup, value); }
        }

        private bool __isShip;
        public bool IsShip {
            get { return __isShip; }
            set { Set(() => IsShip, ref __isShip, value); }
        }

        private bool __isHeli;
        public bool IsHeli {
            get { return __isHeli; }
            set { Set(() => IsHeli, ref __isHeli, value); }
        }

        private bool __isPrivatePlane;
        public bool IsPrivatePlane {
            get { return __isPrivatePlane; }
            set { Set(() => IsPrivatePlane, ref __isPrivatePlane, value); }
        }

        private bool __isRestaurant;
        public bool IsRestaurant {
            get { return __isRestaurant; }
            set { Set(() => IsRestaurant, ref __isRestaurant, value); }
        }

        private bool __isCheckIn;
        public bool IsCheckIn {
            get { return __isCheckIn; }
            set { Set(() => IsCheckIn, ref __isCheckIn, value); }
        }

        private bool __isVisa;
        public bool IsVisa {
            get { return __isVisa; }
            set { Set(() => IsVisa, ref __isVisa, value); }
        }

        private bool __isTravelPkg;
        public bool IsTravelPkg {
            get { return __isTravelPkg; }
            set { Set(() => IsTravelPkg, ref __isTravelPkg, value); }
        }

        private bool __isOtherExp;
        public bool IsOtherExp {
            get { return __isOtherExp; }
            set { Set(() => IsOtherExp, ref __isOtherExp, value); }
        }

        private int? __sequenceNo = 1;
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

        #region CONSTRUCTOR
        public TravelAgencyDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CRMTRAVELAGENCYDTL;
            ModuleTitle = "CRMTRAVELAGENCYDTL";
            TitleName = Lang.typeCRMTRAVELAGENCYDTL_Core;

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
            this.LoadDropDownData();

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                var _lst = ParamIn.bData as ObservableCollection<GetTravelAgencyLstResult>;
                SequenceNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;
                TravelAgencyResult.wSeqNo = SequenceNo.Value;
                __oldTravelAgencyResult.wSeqNo = SequenceNo.Value;

                __oldTravelAgencyResult.wIsHotel = 'N';
                __oldTravelAgencyResult.wIsAirTic = 'N';
                __oldTravelAgencyResult.wIsLeading = 'N';
                __oldTravelAgencyResult.wIsPickup = 'N';
                __oldTravelAgencyResult.wIsShowTic = 'N';
                __oldTravelAgencyResult.wIsTourGuide = 'N';
                __oldTravelAgencyResult.wIsShip = 'N';
                __oldTravelAgencyResult.wIsHelicopter = 'N';
                __oldTravelAgencyResult.wIsPrivatePlane = 'N';
                __oldTravelAgencyResult.wIsRestaurant = 'N';
                __oldTravelAgencyResult.wIsCheckIn = 'N';
                __oldTravelAgencyResult.wIsVisa = 'N';
                __oldTravelAgencyResult.wIsTravelPac = 'N';
                __oldTravelAgencyResult.wIsOtherExp = 'N';

            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                __oldTravelAgencyResult = ParamIn.bData as GetTravelAgencyLstResult;

                if (__oldTravelAgencyResult != null) {
                    TravelAgencyResult.RowID = __oldTravelAgencyResult.RowID;
                    TravelAgencyResult.wCode = __oldTravelAgencyResult.wCode;
                    TravelAgencyResult.wName = __oldTravelAgencyResult.wName;
                    TravelAgencyResult.wStatus = __oldTravelAgencyResult.wStatus;
                    TravelAgencyResult.wSeqNo = __oldTravelAgencyResult.wSeqNo;

                    IsHotel = __oldTravelAgencyResult.wIsHotel == 'Y';
                    IsAir = __oldTravelAgencyResult.wIsAirTic == 'Y';
                    IsShow = __oldTravelAgencyResult.wIsShowTic == 'Y';
                    IsTourGuide = __oldTravelAgencyResult.wIsTourGuide == 'Y';
                    IsLeading = __oldTravelAgencyResult.wIsLeading == 'Y';
                    IsPickup = __oldTravelAgencyResult.wIsPickup == 'Y';
                    IsShip = __oldTravelAgencyResult.wIsShip == 'Y';
                    IsHeli = __oldTravelAgencyResult.wIsHelicopter == 'Y';
                    IsPrivatePlane = __oldTravelAgencyResult.wIsPrivatePlane == 'Y';
                    IsRestaurant = __oldTravelAgencyResult.wIsRestaurant == 'Y';
                    IsCheckIn = __oldTravelAgencyResult.wIsCheckIn == 'Y';
                    IsVisa = __oldTravelAgencyResult.wIsVisa == 'Y';
                    IsTravelPkg = __oldTravelAgencyResult.wIsTravelPac == 'Y';
                    IsOtherExp = __oldTravelAgencyResult.wIsOtherExp == 'Y';

                    UcUpdatedbyVM.IsShow = true;
                    UcUpdatedbyVM.wCreateDate = __oldTravelAgencyResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = __oldTravelAgencyResult.wCreatedByCName;
                    UcUpdatedbyVM.wUpdDt = __oldTravelAgencyResult.wUpdDt;
                    UcUpdatedbyVM.wUpdByCName = __oldTravelAgencyResult.wUpdByCName;

                    SequenceNo = __oldTravelAgencyResult.wSeqNo;

                    this.IsActive = __oldTravelAgencyResult.wStatus == 'A';

                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(TravelAgencyResult.wCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCode));
                return false;
            } else if (string.IsNullOrWhiteSpace(TravelAgencyResult.wName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wName));
                return false;
            } else if (SequenceNo.GetValueOrDefault() == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wSeqNo));
                return false;
            } else if (!new[] { 'A', 'T' }.Contains(TravelAgencyResult.wStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wStatus));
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

                    var _rt = new SetTravelAgencyRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetTravelAgencyResult {
                             RowID = TravelAgencyResult.RowID,
                             wCode = TravelAgencyResult.wCode,
                             wName = TravelAgencyResult.wName,
                             wIsHotel = IsHotel ? 'Y' : 'N',
                             wIsAirTic = IsAir ? 'Y' : 'N',
                             wIsShowTic = IsShow ? 'Y' : 'N',
                             wIsTourGuide = IsTourGuide ? 'Y' : 'N',
                             wIsLeading = IsLeading ? 'Y' : 'N',
                             wIsPickup = IsPickup ? 'Y' : 'N',
                             wIsShip = IsShip ? 'Y' : 'N',
                             wIsHelicopter = IsHeli ? 'Y' : 'N',
                             wIsPrivatePlane = IsPrivatePlane ? 'Y' : 'N',
                             wIsRestaurant = IsRestaurant ? 'Y' : 'N',
                             wIsCheckIn = IsCheckIn ? 'Y' : 'N',
                             wIsVisa = IsVisa ? 'Y' : 'N',
                             wIsTravelPac = IsTravelPkg ? 'Y' : 'N',
                             wIsOtherExp = IsOtherExp ? 'Y' : 'N',
                             wSeqNo = SequenceNo.Value,
                             wStatus = TravelAgencyResult.wStatus,
                             wUpdBy = pUpdBy,
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetTravelAgency(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        //有更新就要清空之前的数据 重新Load
                        CRM.Share.Global.OptionLst.TravelAgencyLst.Cleanup();

                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Travel Agency", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Travel Agency", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareTravelAgencyDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }
        #endregion

        #region PRIVATE FUNCTION
        private void LoadDropDownData() {
            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(CRMStatusOptionLst.Options.Select(item => new Option { Title = item.Title, Key = item.Key }));

            StatusLst = _lst;
        }

        private bool CompareTravelAgencyDtl() {
            char wIsHotel = IsHotel ? 'Y' : 'N';
            char wIsAirTic = IsAir ? 'Y' : 'N';
            char wIsLeading = IsLeading ? 'Y' : 'N';
            char wIsPickup = IsPickup ? 'Y' : 'N';
            char wIsShowTic = IsShow ? 'Y' : 'N';
            char wIsTourGuide = IsTourGuide ? 'Y' : 'N';
            char wIsShip = IsShip ? 'Y' : 'N';
            char wIsHelicopter = IsHeli ? 'Y' : 'N';
            char wIsPrivatePlane = IsPrivatePlane ? 'Y' : 'N';
            char wIsRestaurant = IsRestaurant ? 'Y' : 'N';
            char wIsCheckIn = IsCheckIn ? 'Y' : 'N';
            char wIsVisa = IsVisa ? 'Y' : 'N';
            char wIsTravelPac = IsTravelPkg ? 'Y' : 'N';
            char wIsOtherExp = IsOtherExp ? 'Y' : 'N';

            if (TravelAgencyResult.wCode != __oldTravelAgencyResult.wCode)
                return true;
            else if (wIsAirTic != __oldTravelAgencyResult.wIsAirTic)
                return true;
            else if (wIsHotel != __oldTravelAgencyResult.wIsHotel)
                return true;
            else if (wIsLeading != __oldTravelAgencyResult.wIsLeading)
                return true;
            else if (wIsPickup != __oldTravelAgencyResult.wIsPickup)
                return true;
            else if (wIsShowTic != __oldTravelAgencyResult.wIsShowTic)
                return true;
            else if (wIsTourGuide != __oldTravelAgencyResult.wIsTourGuide)
                return true;
            else if (wIsShip != __oldTravelAgencyResult.wIsShip)
                return true;
            else if (wIsHelicopter != __oldTravelAgencyResult.wIsHelicopter)
                return true;
            else if (wIsPrivatePlane != __oldTravelAgencyResult.wIsPrivatePlane)
                return true;
            else if (wIsRestaurant != __oldTravelAgencyResult.wIsRestaurant)
                return true;
            else if (wIsCheckIn != __oldTravelAgencyResult.wIsCheckIn)
                return true;
            else if (wIsVisa != __oldTravelAgencyResult.wIsVisa)
                return true;
            else if (wIsTravelPac != __oldTravelAgencyResult.wIsTravelPac)
                return true;
            else if (wIsOtherExp != __oldTravelAgencyResult.wIsOtherExp)
                return true;
            else if (TravelAgencyResult.wName != __oldTravelAgencyResult.wName)
                return true;
            else if (SequenceNo != __oldTravelAgencyResult.wSeqNo)
                return true;
            else if (TravelAgencyResult.wStatus != __oldTravelAgencyResult.wStatus)
                return true;

            return false;
        }
        #endregion
    }
}
