using CRM.Master.MasterService;
using CRM.Master.Service;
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
using System.Text.RegularExpressions;
using System.Windows.Input;
namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class HotelSettingDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelSettingDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository __repository;
        private GetHotel_MasterResult _oldHotelResult;
        #endregion private properties

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return this.__regionLst; }
            set {
                Set(() => RegionLst, ref __regionLst, value);
                RaisePropertyChanged("RegionLst");
            }
        }

        private bool __isForUpdate;
        public bool IsForUpdate {
            get { return this.__isForUpdate; }
            set {
                Set(() => IsForUpdate, ref __isForUpdate, value);
                RaisePropertyChanged("IsForUpdate");
            }
        }

        private ICommand __getRegionSelectedCommand;
        public ICommand GetRegionSelectedCommand {
            get {
                if (__getRegionSelectedCommand == null) {
                    __getRegionSelectedCommand = new RelayCommand<object>((param) => LoadDistrictDropDown((param as string)));
                }
                return __getRegionSelectedCommand;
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

        private ObservableCollection<Option> __districtLst;
        public ObservableCollection<Option> DistrictLst {
            get { return this.__districtLst; }
            set {
                Set(() => DistrictLst, ref __districtLst, value);
                RaisePropertyChanged("DistrictLst");
            }
        }


        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this.__currencyLst; }
            set {
                Set(() => CurrencyLst, ref __currencyLst, value);
                RaisePropertyChanged("CurrencyLst");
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

        private Int32? __sequenceNo;
        public Int32? SequenceNo {
            get { return __sequenceNo; }
            set {
                Set(() => SequenceNo, ref __sequenceNo, value);
                RaisePropertyChanged("SequenceNo");
            }
        }

        private bool __isAllotment;
        public bool IsAllotment {
            get { return __isAllotment; }
            set {
                Set(() => IsAllotment, ref __isAllotment, value);
                RaisePropertyChanged("IsAllotment");
            }
        }

        private GetHotel_MasterResult __HotelResultData;
        public GetHotel_MasterResult HotelResultData {
            get { return __HotelResultData; }
            set {
                Set(() => HotelResultData, ref __HotelResultData, value);
                RaisePropertyChanged("HotelResultData");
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
        private Option __selectedRegion;
        public Option SelectedRegion {
            get {
                return __selectedRegion;
            }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                if (HotelResultData != null) { HotelResultData.wLocation = value != null ? value.Key : string.Empty; }
            }
        }

        public HotelSettingDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HOTELSETTINGDTL;
            ModuleTitle = "HOTELDTL";
            TitleName = Lang.typeHOTELDTL_Core;
            base.Set_ViewModel();
        }

        public void LoadDistrictDropDown(string pRegion) {
            if (!string.IsNullOrWhiteSpace(pRegion)) {
                ObservableCollection<Option> _districtLst = new ObservableCollection<Option>();
                _districtLst.Add(new Option { Title = string.Empty, Key = " " });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(x => x.wType == "DISTRICT" && x.wStatus == 'A' && x.wParentCode == pRegion).ToList())
                        _districtLst.Add(new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode });
                }
                DistrictLst = _districtLst;
            }
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            HotelResultData = new GetHotel_MasterResult();
            _oldHotelResult = new GetHotel_MasterResult();
            IsActive = true;
            HotelResultData.wStatus = (char)Status.Active;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetHotel_MasterResult _hotelResult = ParamIn.bData as GetHotel_MasterResult;
                _oldHotelResult = ParamIn.bData as GetHotel_MasterResult;
                if (_hotelResult != null) {
                    if (_hotelResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    IsForUpdate = true;
                    HotelResultData.RowID = _hotelResult.RowID;
                    HotelResultData.wHotelCode = _hotelResult.wHotelCode;
                    HotelResultData.wName = _hotelResult.wName;
                    HotelResultData.wHotelEname = _hotelResult.wHotelEname;
                    HotelResultData.wJname = _hotelResult.wJname;
                    HotelResultData.wThname = _hotelResult.wThname;
                    HotelResultData.wKname = _hotelResult.wKname;
                    HotelResultData.wStatus = _hotelResult.wStatus;
                    HotelResultData.wLocation = _hotelResult.wLocation;
                    HotelResultData.wDistrictCd = _hotelResult.wDistrictCd;
                    HotelResultData.wIsBase = _hotelResult.wIsBase;
                    HotelResultData.wCurrCode = _hotelResult.wCurrCode;
                    HotelResultData.wAddress = _hotelResult.wAddress;
                    HotelResultData.wRemark = _hotelResult.wRemark;
                    HotelResultData.wSMSRemark = _hotelResult.wSMSRemark;
                    HotelResultData.wSeqNo = _hotelResult.wSeqNo;
                    SequenceNo = _hotelResult.wSeqNo;
                    UcUpdatedbyVM.wUpdByCName = _hotelResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _hotelResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _hotelResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _hotelResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                    if (HotelResultData.wIsBase == '1')
                        IsAllotment = true;
                    else
                        IsAllotment = false;
                    Set_CommandEnable(CommandLst.ResetCommand, false);
                }

            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                IsForUpdate = false;
                IsAllotment = true;
                ObservableCollection<GetHotel_MasterResult> record = ParamIn.bData as ObservableCollection<GetHotel_MasterResult>;
                if (record != null && record.Count > 0) {
                    HotelResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                    SequenceNo = record.Max(obj => obj.wSeqNo) + 1;
                } else {
                    HotelResultData.wSeqNo = 1;
                    SequenceNo = 1;
                }
                HotelResultData.wCurrCode = "HKD";
                UcUpdatedbyVM.IsShow = false;
                _oldHotelResult.wCurrCode = HotelResultData.wCurrCode;
                _oldHotelResult.wStatus = HotelResultData.wStatus;
                _oldHotelResult.wSeqNo = HotelResultData.wSeqNo;
                _oldHotelResult.wIsBase = '1';
            }
            HotelResultData.wCrtDt = DateTime.Now;
            LoadDropDown();
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(HotelResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(HotelResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            base.Preload();
        }

        #region ResetCommand
        public override void Run_ResetCommand() {
            HotelResultData = new GetHotel_MasterResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(HotelResultData.wHotelCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotel, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrWhiteSpace(HotelResultData.wName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotel, " " + Lang.wName)));
                return false;
            } else if (string.IsNullOrWhiteSpace(HotelResultData.wLocation)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotel, " " + Lang.msgLocationError)));
                return false;
            } else if (string.IsNullOrWhiteSpace(HotelResultData.wCurrCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotel, " " + Lang.msgCurrencyError)));
                return false;
            } else if (SequenceNo == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAirport, " " + Lang.wSeqNo)));
                return false;
            } else if (string.IsNullOrEmpty(HotelResultData.wSeqNo.ToString())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAirport, " " + Lang.wSeqNo)));
                return false;
            } else if (!Regex.IsMatch(HotelResultData.wHotelCode, @"^[A-Za-z_0-9-]+$")) {
                ShowMessage(DialogType.Caution, Lang.msgHotelCodeFormat);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {

                if (IsAllotment == true)
                    HotelResultData.wIsBase = '1';
                else
                    HotelResultData.wIsBase = '0';

                if (HotelResultData.wHotelEname == null)
                    HotelResultData.wHotelEname = string.Empty;
                if (HotelResultData.wJname == null)
                    HotelResultData.wJname = string.Empty;
                if (HotelResultData.wThname == null)
                    HotelResultData.wThname = string.Empty;
                if (HotelResultData.wKname == null)
                    HotelResultData.wKname = string.Empty;

                List<SetHotelResult> list = new List<SetHotelResult>();
                list.Add(
        new SetHotelResult {
            RowID = HotelResultData.RowID,
            wCode = HotelResultData.wHotelCode,
            wName = HotelResultData.wName,
            wEname = HotelResultData.wHotelEname,
            wJname = HotelResultData.wJname,
            wThname = HotelResultData.wThname,
            wKname = HotelResultData.wKname,
            wRegion = HotelResultData.wLocation,
            wDistrictCd = string.IsNullOrEmpty(HotelResultData.wDistrictCd) ? string.Empty : HotelResultData.wDistrictCd,
            wCurrCode = HotelResultData.wCurrCode,
            wIsBase = HotelResultData.wIsBase,
            wAddress = HotelResultData.wAddress,
            wRemark = HotelResultData.wRemark,
            wSmsRemark = HotelResultData.wSMSRemark,
            wSeqNo = (int)SequenceNo,
            wStatus = (string.IsNullOrEmpty(Convert.ToString(HotelResultData.wStatus)) || HotelResultData.wStatus == '\0') ? 'A' : HotelResultData.wStatus,
            wUpdBy = base.UpdateUserRid ?? 0,
            wUpdDt = DateTime.Now,
        });

                SetHotelRt rt = new SetHotelRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetHotelRp _rp = __repository.SetHotel(rt, ParamIn.bActionType);
                if (_rp.msg == "OK") {
                    CRM.Share.Global.OptionLst.HotelLst.ClearHotelLst();//酒店設定有更改就要清空HotelLst,以便從新Load數據
                    Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel ", ParamIn.bActionType.ToString(), _rp.msg));
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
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
        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetHotel_MasterResult result = _oldHotelResult;
                List<SetHotelResult> list = new List<SetHotelResult>();
                list.Add(
                    new SetHotelResult {
                        RowID = result.RowID,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wStatus = 'T',
                        wIsBase = '0',
                    });
                SetHotelRt rt = new SetHotelRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                __repository.SetHotel(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Hotel Delete", ex.Message));
            }

            base.Run_DelCommand();
            base.Run_CloseCommand();
        }
        #endregion
        private bool CompareHotelSetting() {
            char chkIsAllotment = IsAllotment == true ? '1' : '0';
            if (HotelResultData.wAddress != _oldHotelResult.wAddress)
                return true;
            else if (HotelResultData.wHotelCode != _oldHotelResult.wHotelCode)
                return true;
            else if (HotelResultData.wLocation != _oldHotelResult.wLocation)
                return true;
            else if (HotelResultData.wCurrCode != _oldHotelResult.wCurrCode)
                return true;
            else if (HotelResultData.wDistrictCd != _oldHotelResult.wDistrictCd)
                return true;
            else if (HotelResultData.wHotelEname != _oldHotelResult.wHotelEname)
                return true;
            else if (HotelResultData.wJname != _oldHotelResult.wJname)
                return true;
            else if (HotelResultData.wKname != _oldHotelResult.wKname)
                return true;
            else if (HotelResultData.wName != _oldHotelResult.wName)
                return true;
            else if (SequenceNo != _oldHotelResult.wSeqNo)
                return true;
            else if (HotelResultData.wRemark != _oldHotelResult.wRemark)
                return true;
            else if (HotelResultData.wSMSRemark != _oldHotelResult.wSMSRemark)
                return true;
            else if (HotelResultData.wStatus != _oldHotelResult.wStatus)
                return true;
            else if (HotelResultData.wThname != _oldHotelResult.wThname)
                return true;
            else if (chkIsAllotment != _oldHotelResult.wIsBase)
                return true;


            return false;
        }
        private void LoadDropDown() {

            RegionLst = Helper.Utils.GetLookupList("REGION");

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                ObservableCollection<Option> _districtLst = new ObservableCollection<Option>();
                _districtLst.Add(new Option { Title = string.Empty, Key = " " });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(x => x.wType == "DISTRICT" && x.wStatus == 'A' && x.wParentCode == HotelResultData.wLocation).ToList())
                        _districtLst.Add(new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode.ToString() });
                }
                DistrictLst = _districtLst;
            }

            CurrencyLst = Helper.Utils.GetLookupList("CURRENCY");
            StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
            if (RegionLst != null && RegionLst.Count > 0 && HotelResultData.wLocation != null) {
                SelectedRegion = RegionLst.Where(obj => obj.Key == HotelResultData.wLocation).FirstOrDefault();
            }

        }


    }
}
