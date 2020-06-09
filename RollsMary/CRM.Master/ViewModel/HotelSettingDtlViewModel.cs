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

        #region FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedByVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedByVM ?? (__ucUpdatedByVM = new UcUpdatedbyViewModel { IsShow = false }); }
        }

        private GetHotelLstResult __oldHotelResult = new GetHotelLstResult { wStatus = 'A' };
        private GetHotelLstResult __hotelResult;
        public GetHotelLstResult HotelResult {
            get { return __hotelResult ?? (__hotelResult = new GetHotelLstResult { wStatus = 'A' }); }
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

        private Option __selectedRegion;
        public Option SelectedRegion {
            get { return __selectedRegion; }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                HotelResult.wLocation = (value?.Key).IsNull(string.Empty);
            }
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

        private bool __isAllotment = true;
        public bool IsAllotment {
            get { return __isAllotment; }
            set { Set(() => IsAllotment, ref __isAllotment, value); }
        }

        private int? __sequenceNo;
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

            if (ParamIn.bActionType == ActionType.INSERT) {
                var _lst = ParamIn.bData as ObservableCollection<GetHotelLstResult>;
                SequenceNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;

                HotelResult.wSeqNo = SequenceNo.Value;
                HotelResult.wCurrCode = "HKD";
                HotelResult.wIsSunTrip = 'N';
                HotelResult.wGetKeyMethod = "1";
                HotelResult.wHasWIFI = 'Y';

                __oldHotelResult.wCurrCode = HotelResult.wCurrCode;
                __oldHotelResult.wStatus = HotelResult.wStatus;
                __oldHotelResult.wSeqNo = HotelResult.wSeqNo;
                __oldHotelResult.wIsSunTrip = HotelResult.wIsSunTrip;
                __oldHotelResult.wGetKeyMethod = HotelResult.wGetKeyMethod;
                __oldHotelResult.wHasWIFI = HotelResult.wHasWIFI;
            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                __oldHotelResult = ParamIn.bData as GetHotelLstResult;

                if (__oldHotelResult != null) {
                    HotelResult.RowID = __oldHotelResult.RowID;
                    HotelResult.wHotelCode = __oldHotelResult.wHotelCode;
                    HotelResult.wName = __oldHotelResult.wName;
                    HotelResult.wHotelEname = __oldHotelResult.wHotelEname;
                    HotelResult.wJname = __oldHotelResult.wJname;
                    HotelResult.wThname = __oldHotelResult.wThname;
                    HotelResult.wKname = __oldHotelResult.wKname;
                    HotelResult.wStatus = __oldHotelResult.wStatus;
                    HotelResult.wLocation = __oldHotelResult.wLocation;
                    HotelResult.wDistrictCd = __oldHotelResult.wDistrictCd;
                    HotelResult.wIsBase = __oldHotelResult.wIsBase;
                    HotelResult.wCurrCode = __oldHotelResult.wCurrCode;
                    HotelResult.wAddress = __oldHotelResult.wAddress;
                    HotelResult.wRemark = __oldHotelResult.wRemark;
                    HotelResult.wSMSRemark = __oldHotelResult.wSMSRemark;
                    HotelResult.wSeqNo = __oldHotelResult.wSeqNo;
                    HotelResult.wGetKeyMethod = __oldHotelResult.wGetKeyMethod;
                    HotelResult.wIsSunTrip = __oldHotelResult.wIsSunTrip;
                    HotelResult.wDebitServiceCounter = __oldHotelResult.wDebitServiceCounter;
                    HotelResult.wHasWIFI = __oldHotelResult.wHasWIFI;
                    HotelResult.wNeedEntrancePaper = __oldHotelResult.wNeedEntrancePaper;
                    HotelResult.wEntrancePaperTips = __oldHotelResult.wEntrancePaperTips;
                    HotelResult.wRoomServiceDesc = __oldHotelResult.wRoomServiceDesc;
                    HotelResult.wHotelDesktopDesc = __oldHotelResult.wHotelDesktopDesc;
                    HotelResult.wNeedPassengerName = __oldHotelResult.wNeedPassengerName;
                    HotelResult.wNeedPassengerID = __oldHotelResult.wNeedPassengerID;
                    HotelResult.wNeedPassengerBirthday = __oldHotelResult.wNeedPassengerBirthday;
                    HotelResult.wNeedUploadID = __oldHotelResult.wNeedUploadID;
                    HotelResult.wUploadIDType = __oldHotelResult.wUploadIDType;
                    HotelResult.wRoomQtyOfPerID = __oldHotelResult.wRoomQtyOfPerID;

                    UcUpdatedbyVM.IsShow = true;
                    UcUpdatedbyVM.wCreateDate = __oldHotelResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = __oldHotelResult.wCreatedByCName;
                    UcUpdatedbyVM.wUpdDt = __oldHotelResult.wUpdDt;
                    UcUpdatedbyVM.wUpdByCName = __oldHotelResult.wUpdByCName;

                    SequenceNo = __oldHotelResult.wSeqNo;
                    IsAllotment = __oldHotelResult.wIsBase == '1';
                    IsGetKey_RoomService = __oldHotelResult.wGetKeyMethod == "1" || __oldHotelResult.wGetKeyMethod == "3";
                    IsGetKey_HotelDesktop = __oldHotelResult.wGetKeyMethod == "2" || __oldHotelResult.wGetKeyMethod == "3";

                    this.IsActive = __oldHotelResult.wStatus == 'A';

                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            if (ParamIn.bActionType == ActionType.UPDATE) {
                var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
                _lst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "DISTRICT" && item.wParentCode == HotelResult.wLocation).Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode, IsEnabled = item.wStatus == 'A' }));

                DistrictLst = _lst;
            }

            SelectedRegion = RegionLst?.FirstOrDefault(item => item.Key == HotelResult.wLocation);
            SelectedDebitCounter = ServiceCounterLst?.FirstOrDefault(item => item.Key == HotelResult.wDebitServiceCounter.ToString());

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(HotelResult.wHotelCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCode));
                return false;
            } else if (string.IsNullOrWhiteSpace(HotelResult.wName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wName));
                return false;
            } else if (string.IsNullOrWhiteSpace(HotelResult.wLocation)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wLocation));
                return false;
            } else if (string.IsNullOrWhiteSpace(HotelResult.wCurrCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCurrCode));
                return false;
            } else if (SequenceNo.GetValueOrDefault() == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wSeqNo));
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
                            wRegion = HotelResult.wLocation.IsNull(string.Empty),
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
                            wUpdBy = pUpdBy,
                            wUpdDt = DateTime.Now,
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetHotel(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        CRM.Share.Global.OptionLst.HotelLst.Cleanup(); //酒店設定有更改就要清空HotelLst,以便從新Load數據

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
                IsDirty = CompareHotelDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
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
                var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
                _lst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "DISTRICT" && item.wParentCode == HotelResult.wLocation).Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode, IsEnabled = item.wStatus == 'A' }));

                DistrictLst = _lst;
            }
        }

        private ObservableCollection<Option> LoadServiceCounter() {
            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

            return _lst;
        }

        private bool CompareHotelDtl() {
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
