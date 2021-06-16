using RollsMary.Master.MasterService;
using RollsMary.Master.Model;
using RollsMary.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;


namespace RollsMary.Master.ViewModel {
    public class DeviceDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<DeviceDtlViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion

        #region Constructor
        public DeviceDtlViewModel(IMasterRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private GetDevice_ByRowIDResult _DeviceResult;
        public GetDevice_ByRowIDResult DeviceResult {
            get { return _DeviceResult; }
            set { Set(() => DeviceResult, ref _DeviceResult, value); }
        }

        private RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel _UcCompanyVM;
        public RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
                    _UcCompanyVM.IsShowAllLocation = UcCompanyVM.IsShowComp = _UcCompanyVM.IsShowCurrCode = _UcCompanyVM.IsShowAllCompany = _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.IsShowDropDownComp = true;
                }
                return _UcCompanyVM;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.DEVICEDTL;
            SetDtlTitleName(Lang.txtDeviceDtl);
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }


        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(DeviceResult.wDeviceID) || DeviceResult.wStatus == '\0' || string.IsNullOrEmpty(DeviceResult.wUsageType)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }
        #endregion

        #region private Function
        private async void LoadData() {
            UcCompanyVM.wCompNo = LoginInfo.wCompNo;

            GetDevice_ByRowIDRp _c = await _repository.GetDevice_ByRowId((ParamIn == null) ? -1 : ((EditDeviceMessage)ParamIn).RowId);
            if (_c.msg == "OK") {
                DeviceResult = _c.wLst;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
            }
            if (DeviceResult != null) {
                UcCompanyVM.wCageCodeIn = DeviceResult.wCageCodeIn;
            } else {
                DeviceResult = new GetDevice_ByRowIDResult() {
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wDeviceID = "",
                    wDeviceType = "",
                    wRemarks = "",
                    wUsageType = "",
                    wCurDateTime = DateTime.UtcNow.AddHours(8),
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wUpdBy = LoginInfo.wUserRid ?? 0
                };
            }
        }

        private async void SaveData() {
            try {
                IsBusy = true;

                DeviceResult.wCompNo = UcCompanyVM.wCompNo;
                DeviceResult.wCageCodeIn = UcCompanyVM.wCageCodeIn;
                DeviceResult.wUpdDt = DateTime.UtcNow.AddHours(8);
                DeviceResult.wCurDateTime = ((EditDeviceMessage)ParamIn).pActionType == 'I' ? DateTime.UtcNow.AddHours(8) : DeviceResult.wCurDateTime;
                SetBaseRp _rtn = await _repository.SetDevice(new List<GetDevice_ByRowIDResult>() { DeviceResult }, ((EditDeviceMessage)ParamIn).pActionType);
                if (_rtn.msg == "OK") {
                    DeviceResult.RowID = _rtn.ReturnRowID;
                    ((EditDeviceMessage)ParamIn).pActionType = 'U';
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
            } finally {
                IsBusy = false;
            }
        }
        #endregion
    }
}
