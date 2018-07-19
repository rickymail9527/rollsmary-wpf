using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Inventory.ViewModel {

    /// <summary>
    /// CRM > 庫存 > 供應商記錄 
    /// </summary>
    public class WarehouseDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<WarehouseDtlViewModel>(TypeKey);
            /**************************************************************/
        }


        #region private properties
        private IInventoryRepository _repository;
        #endregion private properties
        public WarehouseDtlViewModel(IInventoryRepository pRepository) {
            _repository = pRepository;
        }

        private string _SelectedDepartment;
        public string SelectedDepartment {
            get { return this._SelectedDepartment; }
            set {
                Set(() => SelectedDepartment, ref _SelectedDepartment, value);
            }
        }

        private string _SelectedStatus;
        public string SelectedStatus {
            get { return this._SelectedStatus; }
            set {
                Set(() => SelectedStatus, ref _SelectedStatus, value);
            }
        }
        private string _departName;
        public string DepartName {
            get { return this._departName; }
            set {
                Set(() => DepartName, ref _departName, value);
            }
        }

        private ObservableCollection<Option> __StatusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__StatusLst; }
            set {
                Set(() => StatusLst, ref __StatusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private ObservableCollection<Option> __DepartmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this.__DepartmentLst; }
            set {
                Set(() => DepartmentLst, ref __DepartmentLst, value);
                RaisePropertyChanged("DepartmentLst");
            }
        }

        private long _WarehouseRid;
        public long WarehouseRid {
            get { return this._WarehouseRid; }
            set {
                Set(() => WarehouseRid, ref _WarehouseRid, value);

            }
        }

        private ObservableCollection<Option> __serviceCountLst;

        public ObservableCollection<Option> ServiceCountLst {
            get { return this.__serviceCountLst; }
            set {
                Set(() => ServiceCountLst, ref __serviceCountLst, value);
            }
        }

        private string __selectedServiceCounter;

        public string selectedServiceCounter {
            get { return this.__selectedServiceCounter; }
            set {
                Set(() => selectedServiceCounter, ref __selectedServiceCounter, value);
            }
        }

        private Option __selectedServiceStrCounter;

        public Option SelectedServiceStrCounter {
            get {
                return __selectedServiceStrCounter;
            }
            set {
                Set(() => SelectedServiceStrCounter, ref __selectedServiceStrCounter, value);
                selectedServiceCounter = value != null ? value.Key : string.Empty;
            }
        }

        private GetWarehouseResult __WarehouseResultData;
        public GetWarehouseResult WarehouseResultData {
            get { return __WarehouseResultData; }
            set {
                Set(() => WarehouseResultData, ref __WarehouseResultData, value);
                RaisePropertyChanged("GetWarehouseResultData");
            }
        }

        private GetWarehouseResult __oldWarehouseResultData;

        private ObservableCollection<GetWarehouseLstResult> __WarehouseLstData;
        public ObservableCollection<GetWarehouseLstResult> WarehouseLstData {
            get { return __WarehouseLstData; }
            set { Set(() => WarehouseLstData, ref __WarehouseLstData, value); }
        }

        private Option __selectedDepart;
        public Option SelectedDepart {
            get { return this.__selectedDepart; }
            set {
                Set(() => SelectedDepart, ref __selectedDepart, value);
                SelectedDepartment = value != null ? value.Key : string.Empty;
            }
        }
        private bool __isActive = true;
        public bool IsActive {
            get { return this.__isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }

        private bool __isDefault = true;
        public bool IsDefault {
            get { return this.__isDefault; }
            set {
                Set(() => IsDefault, ref __isDefault, value);
            }
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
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
            //Set_CommandEnable(CommandLst.SaveCommand, true);


            WarehouseResultData = new GetWarehouseResult();
            __oldWarehouseResultData = new GetWarehouseResult();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadWarehouse(ParamIn.bRowID);
                    WarehouseRid = ParamIn.bRowID;
                    GetWarehouseResult temp = new GetWarehouseResult();
                    RollsMary.Share.Utils.CopyClassProperties(WarehouseResultData, ref temp);
                    __oldWarehouseResultData = temp;
                } else {
                    WarehouseResultData.wStatus = 'A';
                    __oldWarehouseResultData.wStatus = 'A';
                }
            } else {
                WarehouseResultData.wStatus = 'A';
                WarehouseResultData.wDepartmentCode = LoginInfo.wDept;
                SelectedStatus = "A";
                SelectedDepartment = LoginInfo.wDept;
                __oldWarehouseResultData.wStatus = 'A';
                IsDefault = false;
            }
            LoadStatus();
            LoadDepartment();
            if (DepartmentLst != null && DepartmentLst.Count > 0 && SelectedDepartment != null) {
                SelectedDepart = DepartmentLst.Where(obj => obj.Key == SelectedDepartment).FirstOrDefault();
            }
            base.Preload();
        }

        private void LoadWarehouse(long pRowID) {
            try {

                GetWarehouseRt _rt = new GetWarehouseRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetWarehouseRp _u = _repository.GetWarehouse(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetWarehouseResult[] _lst = _u.wLst;
                        WarehouseResultData = _lst.FirstOrDefault();
                        WarehouseRid = _lst.FirstOrDefault().RowID;
                        SelectedStatus = WarehouseResultData.wStatus.ToString();
                        if (SelectedStatus == "T") {
                            IsActive = false;
                        }
                        SelectedDepartment = WarehouseResultData.wDepartmentCode;
                        if (DepartmentLst != null && DepartmentLst.Count > 0 && SelectedDepartment != null) {
                            SelectedDepart = DepartmentLst.Where(obj => obj.Key == SelectedDepartment).FirstOrDefault();
                        }

                        if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                            ObservableCollection<Option> _strCounterList = new ObservableCollection<Option>();
                            if (SysInfo.mServiceCounter.Where(s => s.RowID == WarehouseResultData.wCounterRid).Any() && WarehouseResultData.wCounterRid > 0) {
                                mServiceCounterModel _rec = SysInfo.mServiceCounter.Where(s => s.RowID == WarehouseResultData.wCounterRid).FirstOrDefault();
                                _strCounterList.Add(new Option { Title = _rec.wCode + " - " + _rec.wName, Key = _rec.RowID.ToString() });
                                SelectedServiceStrCounter = _strCounterList.FirstOrDefault();
                            }
                        }

                        IsDefault = WarehouseResultData.wIsDefault == 'Y' ? true : false;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            //部門
            if (SelectedDepart == null) {
                if (!string.IsNullOrWhiteSpace(DepartName) && DepartmentLst != null && DepartmentLst.Count > 0) {
                    if (DepartmentLst.Where(obj => obj.Title == DepartName).ToList().Count == 0) {
                        DepartName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wDepartment)));
                        return false;
                    } else {
                        SelectedDepart = DepartmentLst.Where(dl => dl.Title == DepartName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(DepartName) && (DepartmentLst == null || DepartmentLst.Count == 0)) {
                    DepartName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wDepartment)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(WarehouseResultData.wCName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtChinsesName)));
                return false;
            } else if (string.IsNullOrEmpty(WarehouseResultData.wEName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtEnglishName)));
                return false;
            } else if (string.IsNullOrEmpty(WarehouseResultData.wDepartmentCode)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgDepartmentError)));
                return false;
            } else if (string.IsNullOrEmpty(selectedServiceCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.global_txtServiceCounter)));
                return false;
            } else if (WarehouseResultData.wStatus == default(char) || WarehouseResultData.wStatus == ' ') {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wStatus)));
                return false;
            } else if (IsDuplicated()) {
                ShowMessage(DialogType.Caution, string.Concat(Lang.txtDefaultWarehouse, " - ", Lang.global_msgRecordExist));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    //if (ParamIn.bActionType == ActionType.INSERT) {
                    //    ParamIn.bActionType = ActionType.UPDATE;
                    //} else {
                    //    Run_CloseCommand();
                    //}
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Warehouse Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        private bool SaveResults() {
            try {
                WarehouseResultData.RowID = WarehouseRid;
                WarehouseResultData.wDepartmentCode = SelectedDepartment;
                WarehouseResultData.wCounterRid = Func.ConvertStringToInt64(selectedServiceCounter);
                WarehouseResultData.wIsDefault = IsDefault ? 'Y' : 'N';
                WarehouseResultData.wStatus = Convert.ToChar(SelectedStatus);
                WarehouseResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                SetWarehouseRt _rt = new SetWarehouseRt();
                GetWarehouseResult[] _lst = new GetWarehouseResult[1];
                _lst[0] = WarehouseResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetWarehouseRp _rp = _repository.SetWarehouse(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Warehouse Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        WarehouseResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        //if (ParamIn.bActionType == ActionType.INSERT) {
                        //    LoadWarehouse(_rp.wLst.FirstOrDefault().RowID);
                        // }
                    }
                    GetWarehouseResult temp = new GetWarehouseResult();
                    RollsMary.Share.Utils.CopyClassProperties(WarehouseResultData, ref temp);
                    __oldWarehouseResultData = temp;
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Warehouse Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        #endregion

        private void LoadStatus() {
            //IsBusy = true;
            try {
                ObservableCollection<Option> sList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = sList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }

        private void LoadDepartment() {
            try {
                DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        private bool IsDuplicated() {
            bool _rtn = false;
            if (IsDefault) {
                GetWarehouseLstRt _rt = new GetWarehouseLstRt() {
                    pRowID = 0,
                    pName = string.Empty,
                    pDepartmentCode = SelectedDepartment,
                    pCounterRid = Func.ConvertStringToInt64(selectedServiceCounter),
                    pIsDefault = 'Y',
                    pWarehouseRidXML = null,
                    pStatus = 'A',
                    pPageNum = 1,
                    pPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                GetWarehouseLstRp _u = _repository.GetWarehouseLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        if (ParamIn.bActionType == ActionType.INSERT) {
                            _rtn = true;
                        } else if (_u.wLst.Where(q => q.RowID != WarehouseResultData.RowID).Any()) {
                            _rtn = true;
                        }
                    }
                }
            }
            return _rtn;
        }

        #region CloseCommand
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
        private bool CompareWarehouseDtl() {
            if (WarehouseResultData.wCName != __oldWarehouseResultData.wCName)
                return true;
            else if (WarehouseResultData.wEName != __oldWarehouseResultData.wEName)
                return true;
            else if (SelectedDepartment != __oldWarehouseResultData.wDepartmentCode)
                return true;
            else if (SelectedStatus != __oldWarehouseResultData.wStatus.ToString())
                return true;

            return false;
        }
        #endregion
    }

}
