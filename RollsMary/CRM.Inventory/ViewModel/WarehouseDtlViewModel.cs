using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Inventory.ViewModel {
    public class WarehouseDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<WarehouseDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IInventoryRepository __repository;
        #endregion

        #region PROPERTY
        private GetWarehouseResult __oldWarehouseResult = new GetWarehouseResult { wStatus = 'A' };
        private GetWarehouseResult __warehouseResult;
        public GetWarehouseResult WarehouseResult {
            get {
                return __warehouseResult ?? (__warehouseResult = new GetWarehouseResult {
                    wDepartmentCode = LoginInfo.wDept,
                    wStatus = 'A'
                });
            }
            set { Set(() => WarehouseResult, ref __warehouseResult, value); }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return __departmentLst; }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }

        private ObservableCollection<Option> __serviceCounterLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private Option __selectedDepart;
        public Option SelectedDepart {
            get { return __selectedDepart; }
            set { Set(() => SelectedDepart, ref __selectedDepart, value); }
        }

        private string __departName;
        public string DepartName {
            get { return __departName; }
            set { Set(() => DepartName, ref __departName, value); }
        }

        private Option __selectedServiceCounter;
        public Option SelectedServiceCounter {
            get { return __selectedServiceCounter; }
            set { Set(() => SelectedServiceCounter, ref __selectedServiceCounter, value); }
        }

        private string __serviceCounterName;
        public string ServiceCounterName {
            get { return __serviceCounterName; }
            set { Set(() => ServiceCounterName, ref __serviceCounterName, value); }
        }

        private string __selectedStatus;
        public string SelectedStatus {
            get { return __selectedStatus; }
            set { Set(() => SelectedStatus, ref __selectedStatus, value); }
        }

        private bool __isDefault;
        public bool IsDefault {
            get { return __isDefault; }
            set { Set(() => IsDefault, ref __isDefault, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public WarehouseDtlViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.WAREHOUSEDTL;
            ModuleTitle = "WAREHOUSEDTL";
            TitleName = Lang.typeWAREHOUSEDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                bool hasError = await this.LoadWarehouse(ParamIn.bRowID);
                if (hasError) {
                    base.PopupClose();
                    return;
                }

                Utils.CopyClassProperties(WarehouseResult, ref __oldWarehouseResult);
            }

            SelectedStatus = WarehouseResult.wStatus.ToString();
            SelectedDepart = DepartmentLst?.FirstOrDefault(item => item.Key == WarehouseResult.wDepartmentCode);
            SelectedServiceCounter = ServiceCounterLst?.FirstOrDefault(item => item.KeyID == WarehouseResult.wCounterRid);
            IsDefault = WarehouseResult.wIsDefault == 'Y';

            IsActive = SelectedStatus == "A";

            if (!this.IsActive) {
                Set_CommandEnable(CommandLst.SaveCommand, false);
            }

            this.IsBusy = false;

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //部門
            if (SelectedDepart == null && !string.IsNullOrWhiteSpace(DepartName)) {
                SelectedDepart = DepartmentLst?.FirstOrDefault(item => item.Title == DepartName);
            }

            if (SelectedServiceCounter == null && !string.IsNullOrWhiteSpace(ServiceCounterName)) {
                SelectedServiceCounter = ServiceCounterLst.FirstOrDefault(item => item.Title == ServiceCounterName);
            }

            if (string.IsNullOrWhiteSpace(WarehouseResult.wCName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtChinsesName));
                return false;
            } else if (string.IsNullOrWhiteSpace(WarehouseResult.wEName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtEnglishName));
                return false;
            } else if (string.IsNullOrWhiteSpace(SelectedDepart?.Key)) {
                ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, Lang.wDepartment));
                return false;
            } else if (string.IsNullOrWhiteSpace(SelectedServiceCounter?.Key)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.global_txtServiceCounter));
                return false;
            } else if (!new[] { "A", "T" }.Contains(SelectedStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wStatus));
                return false;
            } else if (IsDuplicated()) {
                ShowMessage(DialogType.Caution, string.Concat(Lang.txtDefaultWarehouse, " - ", Lang.global_msgRecordExist));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                this.IsBusy = true;

                try {
                    var _rt = new SetWarehouseRt {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new GetWarehouseResult{
                            RowID = WarehouseResult.RowID,
                            wCName = WarehouseResult.wCName,
                            wEName = WarehouseResult.wEName,
                            wDepartmentCode = SelectedDepart.Key,
                            wCounterRid = SelectedServiceCounter.Key.TryParse<long>(),
                            wIsDefault = IsDefault ? 'Y' : 'N',
                            wStatus = SelectedStatus.IsNull(" ")[0],
                            wCrtDt = DateTime.Now,
                            wUpdDt = DateTime.Now,
                            RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString()
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetWarehouse(_rt));
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Warehouse", ParamIn.bActionType, _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Warehouse", ParamIn.bActionType, e.Message));
                } finally {
                    IsBusy = false;
                }

                base.Run_SaveCommand();
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareWarehouseDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }
        #endregion

        #region Load Data
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _department = null;
                ObservableCollection<Option> _serviceCounter = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _department = this.LoadDepartment(),
                        () => _serviceCounter = this.LoadServiceCounter(),
                        () => _statusLst = CRM.Share.Global.OptionLst.LookupLst.Get("COMMON_STATUS", false, string.Empty, false));
                });

                this.DepartmentLst = _department;
                this.ServiceCounterLst = _serviceCounter;
                this.StatusLst = _statusLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            }
        }

        private ObservableCollection<Option> LoadDepartment() {
            var _lst = new ObservableCollection<Option> { };
            _lst.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);

            return _lst;
        }

        private ObservableCollection<Option> LoadServiceCounter() {
            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = $"{item.wCode} - {item.wName}", Key = item.RowID.ToString(), KeyID = item.RowID }));

            return _lst;
        }

        private async Task<bool> LoadWarehouse(long pRowID) {
            var hasError = true;

            try {
                var _rt = new GetWarehouseRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.GetWarehouse(_rt));
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        WarehouseResult = _rp.wLst[0];
                        hasError = false;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + e.Message);
            }

            return hasError;
        }

        private bool IsDuplicated() {
            var _exists = false;

            if (IsDefault) {
                var _rt = new GetWarehouseLstRt() {
                    pRowID = 0,
                    pName = string.Empty,
                    pDepartmentCode = SelectedDepart?.Key,
                    pCounterRid = (SelectedServiceCounter?.Key).TryParse<long>(),
                    pIsDefault = 'Y',
                    pWarehouseRidXML = null,
                    pStatus = 'A',
                    pPageNum = 1,
                    pPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                var _rp = __repository.GetWarehouseLst(_rt);

                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    _exists = ParamIn.bActionType == ActionType.INSERT || _rp.wLst.Any(item => item.RowID != WarehouseResult.RowID);
                }
            }

            return _exists;
        }
        #endregion

        #region PRIVATE FUNCTION
        private bool CompareWarehouseDtl() {
            if (WarehouseResult.wCName != __oldWarehouseResult.wCName)
                return true;
            else if (WarehouseResult.wEName != __oldWarehouseResult.wEName)
                return true;
            else if (SelectedDepart?.Key != __oldWarehouseResult.wDepartmentCode)
                return true;
            else if (SelectedServiceCounter?.Key != __oldWarehouseResult.wCounterRid.ToString())
                return true;
            else if ((IsDefault ? 'Y' : 'N') != __oldWarehouseResult.wIsDefault)
                return true;
            else if (SelectedStatus.IsNull(" ")[0] != __oldWarehouseResult.wStatus)
                return true;

            return false;
        }
        #endregion
    }

}
