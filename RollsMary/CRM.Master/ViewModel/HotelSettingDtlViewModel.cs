using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.ViewModel;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    public class HotelSettingDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedByVM != null) {
                __ucUpdatedByVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelSettingDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedByVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedByVM ?? (__ucUpdatedByVM = new UcUpdatedbyViewModel()); }
        }

        private GetHotel_MasterResult __oldHotelResult = new GetHotel_MasterResult();
        private GetHotel_MasterResult __hotelResult;
        public GetHotel_MasterResult HotelResult {
            get { return __hotelResult ?? (__hotelResult = new GetHotel_MasterResult { wStatus = 'A' }); }
            set { Set(() => HotelResult, ref __hotelResult, value); }
        }

        // 地區
        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return __regionLst; }
            set { Set(() => RegionLst, ref __regionLst, value); }
        }

        // 地區下區域（更具體的地方）
        private ObservableCollection<Option> __districtLst;
        public ObservableCollection<Option> DistrictLst {
            get { return __districtLst; }
            set { Set(() => DistrictLst, ref __districtLst, value); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return __currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private ReadOnlyObservableCollection<Option> __YNLst;
        public ReadOnlyObservableCollection<Option> YNLst {
            get {
                if (__YNLst == null) {
                    __YNLst = new ReadOnlyObservableCollection<Option>(new ObservableCollection<Option> {
                        new Option { Key = "Y", Title = "Y - " + Lang.global_txtYes },
                        new Option { Key = "N", Title = "N - " + Lang.global_txtNo }
                    });
                }

                return __YNLst;
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __serviceCounterLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private Option __selectedDebitCounter;
        public Option SelectedDebitCounter {
            get { return __selectedDebitCounter; }
            set {
                Set(() => SelectedDebitCounter, ref __selectedDebitCounter, value);
                HotelResult.wDebitServiceCounter = (value?.Key).TryParse<long>();
            }
        }

        private int? __sequenceNo;
        public int? SequenceNo {
            get { return __sequenceNo; }
            set { Set(() => SequenceNo, ref __sequenceNo, value); }
        }

        private Option __selectedRegion;
        public Option SelectedRegion {
            get { return __selectedRegion; }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                HotelResult.wLocation = (value?.Key).IsNull(string.Empty);
            }
        }

        private bool __isAllotment = true;
        public bool IsAllotment {
            get { return __isAllotment; }
            set { Set(() => IsAllotment, ref __isAllotment, value); }
        }

        private bool __isGetKey_RoomService;
        public bool IsGetKey_RoomService {
            get { return __isGetKey_RoomService; }
            set { Set(() => IsGetKey_RoomService, ref __isGetKey_RoomService, value); }
        }

        private bool __isGetKey_HotelDesktop;
        public bool IsGetKey_HotelDesktop {
            get { return __isGetKey_HotelDesktop; }
            set { Set(() => IsGetKey_HotelDesktop, ref __isGetKey_HotelDesktop, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __regionSelectionChangedCommand;
        public ICommand RegionSelectionChangedCommand {
            get { return __regionSelectionChangedCommand ?? (__regionSelectionChangedCommand = new RelayCommand<string>(LoadDistrictDropDown)); }
        }
        #endregion

        #region CONSTRUCTOR
        public HotelSettingDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.HOTELSETTINGDTL;
            ModuleTitle = "HOTELDTL";
            TitleName = Lang.typeHOTELDTL_Core;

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
                var _lst = ParamIn.bData as ObservableCollection<GetHotel_MasterResult>;

                SequenceNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;
                HotelResult.wSeqNo = SequenceNo.GetValueOrDefault(1);
                HotelResult.wCurrCode = "HKD";
                HotelResult.wIsSunTrip = 'N';
                HotelResult.wGetKeyMethod = "1";
                HotelResult.wHasWIFI = 'Y';

                __oldHotelResult.wCurrCode = HotelResult.wCurrCode;
                __oldHotelResult.wStatus = HotelResult.wStatus;
                __oldHotelResult.wSeqNo = HotelResult.wSeqNo;
                __oldHotelResult.wIsSunTrip = 'N';
                __oldHotelResult.wIsBase = '1';
                __oldHotelResult.wGetKeyMethod = "1";
                __oldHotelResult.wHasWIFI = 'Y';

                UcUpdatedbyVM.IsShow = false;
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                var _hotelResult = __oldHotelResult = ParamIn.bData as GetHotel_MasterResult;

                if (_hotelResult != null) {
                    SequenceNo = _hotelResult.wSeqNo;
                    IsAllotment = _hotelResult.wIsBase == '1';
                    IsGetKey_RoomService = _hotelResult.wGetKeyMethod == "1" || _hotelResult.wGetKeyMethod == "3";
                    IsGetKey_HotelDesktop = _hotelResult.wGetKeyMethod == "2" || _hotelResult.wGetKeyMethod == "3";

                    HotelResult.RowID = _hotelResult.RowID;
                    HotelResult.wHotelCode = _hotelResult.wHotelCode;
                    HotelResult.wName = _hotelResult.wName;
                    HotelResult.wHotelEname = _hotelResult.wHotelEname;
                    HotelResult.wJname = _hotelResult.wJname;
                    HotelResult.wThname = _hotelResult.wThname;
                    HotelResult.wKname = _hotelResult.wKname;
                    HotelResult.wStatus = _hotelResult.wStatus;
                    HotelResult.wLocation = _hotelResult.wLocation;
                    HotelResult.wDistrictCd = _hotelResult.wDistrictCd;
                    HotelResult.wIsBase = _hotelResult.wIsBase;
                    HotelResult.wCurrCode = _hotelResult.wCurrCode;
                    HotelResult.wAddress = _hotelResult.wAddress;
                    HotelResult.wRemark = _hotelResult.wRemark;
                    HotelResult.wSMSRemark = _hotelResult.wSMSRemark;
                    HotelResult.wSeqNo = _hotelResult.wSeqNo;
                    HotelResult.wGetKeyMethod = _hotelResult.wGetKeyMethod;
                    HotelResult.wIsSunTrip = _hotelResult.wIsSunTrip;
                    HotelResult.wDebitServiceCounter = _hotelResult.wDebitServiceCounter;
                    HotelResult.wHasWIFI = _hotelResult.wHasWIFI;
                    HotelResult.wNeedEntrancePaper = _hotelResult.wNeedEntrancePaper;
                    HotelResult.wEntrancePaperTips = _hotelResult.wEntrancePaperTips;
                    HotelResult.wRoomServiceDesc = _hotelResult.wRoomServiceDesc;
                    HotelResult.wHotelDesktopDesc = _hotelResult.wHotelDesktopDesc;
                    HotelResult.wNeedPassengerName = _hotelResult.wNeedPassengerName;
                    HotelResult.wNeedPassengerID = _hotelResult.wNeedPassengerID;
                    HotelResult.wNeedPassengerBirthday = _hotelResult.wNeedPassengerBirthday;
                    HotelResult.wNeedUploadID = _hotelResult.wNeedUploadID;
                    HotelResult.wUploadIDType = _hotelResult.wUploadIDType;
                    HotelResult.wRoomQtyOfPerID = _hotelResult.wRoomQtyOfPerID;

                    UcUpdatedbyVM.IsShow = true;
                    UcUpdatedbyVM.wUpdByCName = _hotelResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _hotelResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _hotelResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _hotelResult.wCreatedByCName;
                }
            }

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = " " } };
                _lst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "DISTRICT" && item.wStatus == 'A' && item.wParentCode == HotelResult.wLocation).Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode }));

                DistrictLst = _lst;
            }

            if (RegionLst?.Count > 0 && !string.IsNullOrWhiteSpace(HotelResult.wLocation))
                SelectedRegion = RegionLst.FirstOrDefault(item => item.Key == HotelResult.wLocation);

            if (ServiceCounterLst?.Count > 0 && HotelResult.wDebitServiceCounter > 0)
                SelectedDebitCounter = ServiceCounterLst.FirstOrDefault(item => item.Key == HotelResult.wDebitServiceCounter.ToString());

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(HotelResult.wHotelCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotel, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrWhiteSpace(HotelResult.wName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotel, " " + Lang.wName)));
                return false;
            } else if (string.IsNullOrWhiteSpace(HotelResult.wLocation)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotel, " " + Lang.msgLocationError)));
                return false;
            } else if (string.IsNullOrWhiteSpace(HotelResult.wCurrCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotel, " " + Lang.msgCurrencyError)));
                return false;
            } else if (SequenceNo == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAirport, " " + Lang.wSeqNo)));
                return false;
            } else if (string.IsNullOrEmpty(HotelResult.wSeqNo.ToString())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAirport, " " + Lang.wSeqNo)));
                return false;
            } else if (!Regex.IsMatch(HotelResult.wHotelCode, @"^[A-Za-z_0-9-]+$")) {
                ShowMessage(DialogType.Caution, Lang.msgHotelCodeFormat);
                return false;
            } else if (!(this.IsGetKey_RoomService || this.IsGetKey_HotelDesktop)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wKeyCollectionMethod));
                return false;
            } else if (HotelResult.wDebitServiceCounter <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wDebitServiceCounter));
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

                    var _rt = new SetHotelRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetHotelResult {
                            RowID = HotelResult.RowID,
                            wCode = HotelResult.wHotelCode,
                            wName = HotelResult.wName,
                            wEname = HotelResult.wHotelEname.IsNull(string.Empty),
                            wJname = HotelResult.wJname.IsNull(string.Empty),
                            wThname = HotelResult.wThname.IsNull(string.Empty),
                            wKname = HotelResult.wKname.IsNull(string.Empty),
                            wRegion = HotelResult.wLocation,
                            wDistrictCd = HotelResult.wDistrictCd.IsNull(string.Empty),
                            wCurrCode = HotelResult.wCurrCode,
                            wIsBase = IsAllotment ? '1' : '0',
                            wAddress = HotelResult.wAddress,
                            wRemark = HotelResult.wRemark,
                            wSmsRemark = HotelResult.wSMSRemark,
                            wSeqNo = SequenceNo.GetValueOrDefault(1),
                            wGetKeyMethod = this.IsGetKey_RoomService & this.IsGetKey_HotelDesktop ? "3" : (this.IsGetKey_RoomService ? "1" : "2"),
                            wIsSunTrip = HotelResult.wIsSunTrip == 'Y' ? 'Y' : 'N',
                            wDebitServiceCounter = HotelResult.wDebitServiceCounter,
                            wHasWIFI = HotelResult.wHasWIFI == 'Y' ? 'Y' : 'N',
                            wNeedEntrancePaper = HotelResult.wNeedEntrancePaper == 'Y' ? 'Y' : 'N',
                            wEntrancePaperTips = HotelResult.wEntrancePaperTips.IsNull(string.Empty),
                            wRoomServiceDesc = HotelResult.wRoomServiceDesc.IsNull(string.Empty),
                            wHotelDesktopDesc = HotelResult.wHotelDesktopDesc.IsNull(string.Empty),
                            wNeedPassengerName = HotelResult.wNeedPassengerName == 'Y' ? 'Y' : 'N',
                            wNeedPassengerID = HotelResult.wNeedPassengerID == 'Y' ? 'Y' : 'N',
                            wNeedPassengerBirthday = HotelResult.wNeedPassengerBirthday == 'Y' ? 'Y' : 'N',
                            wNeedUploadID = HotelResult.wNeedUploadID == 'Y' ? 'Y' : 'N',
                            wUploadIDType = HotelResult.wUploadIDType.IsNull(string.Empty),
                            wRoomQtyOfPerID = HotelResult.wRoomQtyOfPerID,
                            wStatus = HotelResult.wStatus == 'T' ? 'T' : 'A',
                            wCrtBy = pUpdBy,
                            wCrtDt = DateTime.Now,
                            wUpdBy = pUpdBy,
                            wUpdDt = DateTime.Now,
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetHotel(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        CRM.Share.Global.OptionLst.HotelLst.Clear(); //酒店設定有更改就要清空HotelLst,以便從新Load數據

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel ", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel ", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }

                base.Run_SaveCommand();
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareHotelSetting();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }

        public override async void Run_DelCommand() {
            if (!this.IsBusy && __oldHotelResult != null) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new SetHotelRt {
                        bActionType = 'D',
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetHotelResult {
                            RowID = __oldHotelResult.RowID,
                            wUpdBy = pUpdBy,
                            wStatus = 'T',
                            wIsBase = '0',
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetHotel(_rt, ActionType.DELETE));
                    if (_rp.msg == "OK") {
                        CRM.Share.Global.OptionLst.HotelLst.Clear(); //酒店設定有更改就要清空HotelLst,以便從新Load數據

                        base.Run_DelCommand();
                        base.Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel ", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Hotel Delete", e.Message));
                } finally {
                    this.IsBusy = false;
                }
            }
        }
        #endregion

        private void LoadDropDownData() {
            RegionLst = Helper.Utils.GetLookupList("REGION");
            CurrencyLst = Helper.Utils.GetLookupList("CURRENCY");
            StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
            ServiceCounterLst = this.LoadServiceCounter();
        }

        private void LoadDistrictDropDown(string pRegion) {
            DistrictLst?.Clear();

            if (!string.IsNullOrWhiteSpace(pRegion)) {
                var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = " " } };
                _lst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "DISTRICT" && item.wStatus == 'A' && item.wParentCode == pRegion).Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode }));

                DistrictLst = _lst;
            }
        }

        private ObservableCollection<Option> LoadServiceCounter() {
            var _list = new ObservableCollection<Option>();
            _list.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _list;
        }

        private bool CompareHotelSetting() {
            if (HotelResult.wAddress != __oldHotelResult.wAddress)
                return true;
            else if (HotelResult.wHotelCode != __oldHotelResult.wHotelCode)
                return true;
            else if (HotelResult.wLocation != __oldHotelResult.wLocation)
                return true;
            else if (HotelResult.wCurrCode != __oldHotelResult.wCurrCode)
                return true;
            else if (HotelResult.wDistrictCd != __oldHotelResult.wDistrictCd)
                return true;
            else if (HotelResult.wHotelEname != __oldHotelResult.wHotelEname)
                return true;
            else if (HotelResult.wJname != __oldHotelResult.wJname)
                return true;
            else if (HotelResult.wKname != __oldHotelResult.wKname)
                return true;
            else if (HotelResult.wName != __oldHotelResult.wName)
                return true;
            else if (SequenceNo != __oldHotelResult.wSeqNo)
                return true;
            else if (HotelResult.wRemark != __oldHotelResult.wRemark)
                return true;
            else if (HotelResult.wSMSRemark != __oldHotelResult.wSMSRemark)
                return true;
            else if (HotelResult.wStatus != __oldHotelResult.wStatus)
                return true;
            else if (HotelResult.wThname != __oldHotelResult.wThname)
                return true;
            else if ((IsAllotment == true ? '1' : '0') != __oldHotelResult.wIsBase)
                return true;
            else if (HotelResult.wIsSunTrip != __oldHotelResult.wIsSunTrip)
                return true;
            else if (HotelResult.wHasWIFI != __oldHotelResult.wHasWIFI)
                return true;
            else if (HotelResult.wNeedEntrancePaper != __oldHotelResult.wNeedEntrancePaper)
                return true;
            else if (HotelResult.wEntrancePaperTips != __oldHotelResult.wEntrancePaperTips)
                return true;
            else if (HotelResult.wRoomServiceDesc != __oldHotelResult.wRoomServiceDesc)
                return true;
            else if (HotelResult.wHotelDesktopDesc != __oldHotelResult.wHotelDesktopDesc)
                return true;
            else if (HotelResult.wNeedPassengerName != __oldHotelResult.wNeedPassengerName)
                return true;
            else if (HotelResult.wNeedPassengerID != __oldHotelResult.wNeedPassengerID)
                return true;
            else if (HotelResult.wNeedPassengerBirthday != __oldHotelResult.wNeedPassengerBirthday)
                return true;
            else if (HotelResult.wNeedUploadID != __oldHotelResult.wNeedUploadID)
                return true;
            else if (HotelResult.wUploadIDType != __oldHotelResult.wUploadIDType)
                return true;

            return false;
        }
    }
}
