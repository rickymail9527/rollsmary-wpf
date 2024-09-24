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
    public class TravelAgencyDtlViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TravelAgencyDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository _repository;
        private GetTravelAgencyResult _oldTravelAgencyResult;
        #endregion private properties

        private ObservableCollection<Option> _statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this._statusLst; }
            set {
                Set(() => StatusLst, ref _statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }
        private bool _isHotel;
        public bool IsHotel {
            get { return this._isHotel; }
            set {
                this._isHotel = value;
                RaisePropertyChanged("IsHotel");
            }
        }

        private bool _isTourGuide;
        public bool IsTourGuide {
            get { return this._isTourGuide; }
            set {
                this._isTourGuide = value;
                RaisePropertyChanged("IsTourGuide");
            }
        }

        private bool _isLeading;
        public bool IsLeading {
            get { return this._isLeading; }
            set {
                this._isLeading = value;
                RaisePropertyChanged("IsLeading");
            }
        }

        private bool _isPickup;
        public bool IsPickup {
            get { return this._isPickup; }
            set {
                this._isPickup = value;
                RaisePropertyChanged("IsPickup");
            }
        }

        private bool _isShip;
        public bool IsShip {
            get { return this._isShip; }
            set {
                this._isShip = value;
                RaisePropertyChanged("IsShip");
            }
        }

        private bool _isHelicopter;
        public bool IsHelicopter {
            get { return this._isHelicopter; }
            set {
                this._isHelicopter = value;
                RaisePropertyChanged("IsHelicopter");
            }
        }

        private bool _isPrivatePlane;
        public bool IsPrivatePlane {
            get { return this._isPrivatePlane; }
            set {
                this._isPrivatePlane = value;
                RaisePropertyChanged("IsPrivatePlane");
            }
        }

        private bool _isRestaurant;
        public bool IsRestaurant {
            get { return this._isRestaurant; }
            set {
                this._isRestaurant = value;
                RaisePropertyChanged("IsRestaurant");
            }
        }

        private bool _isCheckIn;
        public bool IsCheckIn {
            get { return this._isCheckIn; }
            set {
                this._isCheckIn = value;
                RaisePropertyChanged("IsCheckIn");
            }
        }

        private bool _isVisa;
        public bool IsVisa {
            get { return this._isVisa; }
            set {
                this._isVisa = value;
                RaisePropertyChanged("IsVisa");
            }
        }

        private bool _isTravelPac;
        public bool IsTravelPac {
            get { return this._isTravelPac; }
            set {
                this._isTravelPac = value;
                RaisePropertyChanged("IsTravelPac");
            }
        }
        //2024-08-13 Osborn add
        private bool _isGolfCourse;
        public bool IsGolfCourse {
            get { return this._isGolfCourse; }
            set {
                this._isGolfCourse = value;
                RaisePropertyChanged("IsGolfCourse");
            }
        }

        private bool _isOtherExp;
        public bool IsOtherExp {
            get { return this._isOtherExp; }
            set {
                this._isOtherExp = value;
                RaisePropertyChanged("IsOtherExp");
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

        private bool _isShowTic;
        public bool IsShowTic {
            get { return this._isShowTic; }
            set {
                this._isShowTic = value;
                RaisePropertyChanged("IsShowTic");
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
        private bool _isAirTic;
        public bool IsAirTic {
            get { return this._isAirTic; }
            set {
                this._isAirTic = value;
                RaisePropertyChanged("IsAirTic");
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

        private GetTravelAgencyResult __TravelAgencyResultData;
        public GetTravelAgencyResult TravelAgencyResultData {
            get { return __TravelAgencyResultData; }
            set {
                Set(() => TravelAgencyResultData, ref __TravelAgencyResultData, value);
                RaisePropertyChanged("TravelAgencyResultData");
            }
        }

        public TravelAgencyDtlViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRMTRAVELAGENCYDTL;
            ModuleTitle = "CRMTRAVELAGENCYDTL";
            TitleName = Lang.typeCRMTRAVELAGENCYDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            _oldTravelAgencyResult = new GetTravelAgencyResult();
            TravelAgencyResultData = new GetTravelAgencyResult();
            IsActive = true;
            TravelAgencyResultData.wStatus = (char)Status.Active;
            _oldTravelAgencyResult.wStatus = TravelAgencyResultData.wStatus;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetTravelAgencyResult _travelAgencyResult = ParamIn.bData as GetTravelAgencyResult;
                _oldTravelAgencyResult = ParamIn.bData as GetTravelAgencyResult;
                if (_travelAgencyResult != null) {
                    if (_travelAgencyResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    TravelAgencyResultData.RowID = _travelAgencyResult.RowID;
                    TravelAgencyResultData.wCode = _travelAgencyResult.wCode;
                    TravelAgencyResultData.wName = _travelAgencyResult.wName;
                    IsHotel = _travelAgencyResult.wIsHotel.Equals('Y');
                    IsAirTic = _travelAgencyResult.wIsAirTic.Equals('Y');
                    IsShowTic = _travelAgencyResult.wIsShowTic.Equals('Y');
                    IsTourGuide = _travelAgencyResult.wIsTourGuide.Equals('Y');
                    IsLeading = _travelAgencyResult.wIsLeading.Equals('Y');
                    IsPickup = _travelAgencyResult.wIsPickup.Equals('Y');
                    IsShip = _travelAgencyResult.wIsShip.Equals('Y');
                    IsHelicopter = _travelAgencyResult.wIsHelicopter.Equals('Y');
                    IsPrivatePlane = _travelAgencyResult.wIsPrivatePlane.Equals('Y');
                    IsRestaurant = _travelAgencyResult.wIsRestaurant.Equals('Y');
                    IsCheckIn = _travelAgencyResult.wIsCheckIn.Equals('Y');
                    IsVisa = _travelAgencyResult.wIsVisa.Equals('Y');
                    IsTravelPac = _travelAgencyResult.wIsTravelPac.Equals('Y');
                    //2024-08-13 Osborn add
                    IsGolfCourse = _travelAgencyResult.wIsGolfCourse.Equals('Y');
                    IsOtherExp = _travelAgencyResult.wIsOtherExp.Equals('Y');
                    TravelAgencyResultData.wStatus = _travelAgencyResult.wStatus;
                    TravelAgencyResultData.wSeqNo = _travelAgencyResult.wSeqNo;
                    SequenceNo = _travelAgencyResult.wSeqNo;
                    UcUpdatedbyVM.wUpdByCName = _travelAgencyResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _travelAgencyResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _travelAgencyResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _travelAgencyResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                }

            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ObservableCollection<GetTravelAgencyResult> record = ParamIn.bData as ObservableCollection<GetTravelAgencyResult>;
                if (record != null && record.Count > 0) {
                    TravelAgencyResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                    SequenceNo = record.Max(obj => obj.wSeqNo) + 1;
                    _oldTravelAgencyResult.wSeqNo = TravelAgencyResultData.wSeqNo;
                } else {
                    TravelAgencyResultData.wSeqNo = 1;
                    SequenceNo = 1;
                    _oldTravelAgencyResult.wSeqNo = 1;
                }
                UcUpdatedbyVM.IsShow = false;
                _oldTravelAgencyResult.wIsAirTic = 'N';
                _oldTravelAgencyResult.wIsHotel = 'N';
                _oldTravelAgencyResult.wIsLeading = 'N';
                _oldTravelAgencyResult.wIsPickup = 'N';
                _oldTravelAgencyResult.wIsShowTic = 'N';
                _oldTravelAgencyResult.wIsTourGuide = 'N';
                _oldTravelAgencyResult.wIsShip = 'N';
                _oldTravelAgencyResult.wIsHelicopter = 'N';
                _oldTravelAgencyResult.wIsPrivatePlane = 'N';
                _oldTravelAgencyResult.wIsRestaurant = 'N';
                _oldTravelAgencyResult.wIsCheckIn = 'N';
                _oldTravelAgencyResult.wIsVisa = 'N';
                _oldTravelAgencyResult.wIsTravelPac = 'N';
                _oldTravelAgencyResult.wIsGolfCourse = 'N';
                _oldTravelAgencyResult.wIsOtherExp = 'N';
            }

            LoadData();
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(TravelAgencyResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(TravelAgencyResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));

            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            TravelAgencyResultData = new GetTravelAgencyResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(TravelAgencyResultData.wCode) || TravelAgencyResultData.wCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelAgency, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrEmpty(TravelAgencyResultData.wName) || TravelAgencyResultData.wName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelAgency, " " + Lang.wName)));
                return false;
            } else if (SequenceNo == null || SequenceNo.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelAgency, " " + Lang.wSeqNo)));
                return false;
            } else if (string.IsNullOrEmpty(TravelAgencyResultData.wSeqNo.ToString())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelAgency, " " + Lang.wSeqNo)));
                return false;
            } else if (TravelAgencyResultData.wStatus == '\0') {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollectionPoint, " " + Lang.wStatus)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                List<SetTravelAgencyResult> list = new List<SetTravelAgencyResult>();
                list.Add(
                     new SetTravelAgencyResult {
                         RowID = TravelAgencyResultData.RowID,
                         wCode = TravelAgencyResultData.wCode,
                         wName = TravelAgencyResultData.wName,
                         wIsHotel = (IsHotel) ? 'Y' : 'N',
                         wIsAirTic = (IsAirTic) ? 'Y' : 'N',
                         wIsShowTic = (IsShowTic) ? 'Y' : 'N',
                         wIsTourGuide = (IsTourGuide) ? 'Y' : 'N',
                         wIsLeading = (IsLeading) ? 'Y' : 'N',
                         wIsPickup = (IsPickup) ? 'Y' : 'N',
                         wSeqNo = (int)SequenceNo,
                         wStatus = TravelAgencyResultData.wStatus,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = DateTime.Now,
                         wIsShip = (IsShip) ? 'Y' : 'N',
                         wIsHelicopter = (IsHelicopter) ? 'Y' : 'N',
                         wIsPrivatePlane = (IsPrivatePlane) ? 'Y' : 'N',
                         wIsRestaurant = (IsRestaurant) ? 'Y' : 'N',
                         wIsCheckIn = (IsCheckIn) ? 'Y' : 'N',
                         wIsVisa = (IsVisa) ? 'Y' : 'N',
                         wIsTravelPac = (IsTravelPac) ? 'Y' : 'N',
                         //2024-09-05 Osborn add
                         wIsGolfCourse = (IsGolfCourse)?'Y':'N',
                         wIsOtherExp = (IsOtherExp) ? 'Y' : 'N',
                     });

                SetTravelAgencyRt rt = new SetTravelAgencyRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                var _rp = _repository.SetTravelAgency(rt, ParamIn.bActionType);
                if (_rp?.msg == "OK") {
                    //有更新就要清空之前的数据 重新Load
                    CRM.Share.Global.OptionLst.TravelAgencyList.Cleanup();
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Travel Agency", ParamIn.bActionType.ToString(), _rp?.msg));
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
                IsDirty = CompareTravelAgencyDtl();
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
                GetTravelAgencyResult result = _oldTravelAgencyResult;
                List<SetTravelAgencyResult> list = new List<SetTravelAgencyResult>();
                list.Add(
                        new SetTravelAgencyResult {
                            RowID = result.RowID,
                            wCode = result.wCode,
                            wName = result.wName,
                            wIsHotel = result.wIsHotel,
                            wIsAirTic = result.wIsAirTic,
                            wIsShowTic = result.wIsShowTic,
                            wIsTourGuide = result.wIsTourGuide,
                            wIsLeading = result.wIsLeading,
                            wIsPickup = result.wIsPickup,
                            wSeqNo = result.wSeqNo,
                            wStatus = result.wStatus,
                            wUpdBy = base.UpdateUserRid ?? 0,
                            wUpdDt = DateTime.Now,
                            wIsShip = result.wIsShip,
                            wIsHelicopter = result.wIsHelicopter,
                            wIsPrivatePlane = result.wIsPrivatePlane,
                            wIsRestaurant = result.wIsRestaurant,
                            wIsCheckIn = result.wIsCheckIn,
                            wIsVisa = result.wIsVisa,
                            wIsTravelPac = result.wIsTravelPac,
                            //2024-09-05 Osborn add
                            wIsGolfCourse=result.wIsGolfCourse,
                            wIsOtherExp = result.wIsOtherExp
                        });
                SetTravelAgencyRt rt = new SetTravelAgencyRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                SetTravelAgencyRp _rp = _repository.SetTravelAgency(rt, ActionType.DELETE);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Service Counter Delete", ex.Message));
            }
        }
        #endregion
        #endregion
        private bool CompareTravelAgencyDtl() {
            char wIsHotel = IsHotel == true ? 'Y' : 'N';
            char wIsAirTic = IsAirTic == true ? 'Y' : 'N';
            char wIsLeading = IsLeading == true ? 'Y' : 'N';
            char wIsPickup = IsPickup == true ? 'Y' : 'N';
            char wIsShowTic = IsShowTic == true ? 'Y' : 'N';
            char wIsTourGuide = IsTourGuide == true ? 'Y' : 'N';
            char wIsShip = IsShip == true ? 'Y' : 'N';
            char wIsHelicopter = IsHelicopter == true ? 'Y' : 'N';
            char wIsPrivatePlane = IsPrivatePlane == true ? 'Y' : 'N';
            char wIsRestaurant = IsRestaurant == true ? 'Y' : 'N';
            char wIsCheckIn = IsCheckIn == true ? 'Y' : 'N';
            char wIsVisa = IsVisa == true ? 'Y' : 'N';
            char wIsTravelPac = IsTravelPac == true ? 'Y' : 'N';
            //2024-08-13 Osborn add
            char wIsGolfCourse = IsGolfCourse == true ? 'Y' : 'N';
            char wIsOtherExp = IsOtherExp == true ? 'Y' : 'N';

            if (TravelAgencyResultData.wCode != _oldTravelAgencyResult.wCode)
                return true;
            else if (wIsAirTic != _oldTravelAgencyResult.wIsAirTic)
                return true;
            else if (wIsHotel != _oldTravelAgencyResult.wIsHotel)
                return true;
            else if (wIsLeading != _oldTravelAgencyResult.wIsLeading)
                return true;
            else if (wIsPickup != _oldTravelAgencyResult.wIsPickup)
                return true;
            else if (wIsShowTic != _oldTravelAgencyResult.wIsShowTic)
                return true;
            else if (wIsTourGuide != _oldTravelAgencyResult.wIsTourGuide)
                return true;
            else if (wIsShip != _oldTravelAgencyResult.wIsShip)
                return true;
            else if (wIsHelicopter != _oldTravelAgencyResult.wIsHelicopter)
                return true;

            else if (wIsPrivatePlane != _oldTravelAgencyResult.wIsPrivatePlane)
                return true;

            else if (wIsRestaurant != _oldTravelAgencyResult.wIsRestaurant)
                return true;
            else if (wIsCheckIn != _oldTravelAgencyResult.wIsCheckIn)
                return true;
            else if (wIsVisa != _oldTravelAgencyResult.wIsVisa)
                return true;
            else if (wIsTravelPac != _oldTravelAgencyResult.wIsTravelPac)
                return true;
            //2024-08-13 Osborn add
            else if (wIsGolfCourse != _oldTravelAgencyResult.wIsGolfCourse) 
                return true;
            else if (wIsOtherExp != _oldTravelAgencyResult.wIsOtherExp)
                return true;
            else if (TravelAgencyResultData.wName != _oldTravelAgencyResult.wName)
                return true;
            else if (SequenceNo != _oldTravelAgencyResult.wSeqNo)
                return true;
            else if (TravelAgencyResultData.wStatus != _oldTravelAgencyResult.wStatus)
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
