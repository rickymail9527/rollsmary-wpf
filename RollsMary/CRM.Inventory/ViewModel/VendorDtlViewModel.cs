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
    public class VendorDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<VendorDtlViewModel>(TypeKey);
            /**************************************************************/
        }


        #region private properties
        private IInventoryRepository _repository;
        #endregion private properties
        public VendorDtlViewModel(IInventoryRepository pRepository) {
            _repository = pRepository;
        }

        private string _SelectedType;
        public string SelectedType {
            get { return this._SelectedType; }
            set {
                Set(() => SelectedType, ref _SelectedType, value);
            }
        }

        private string _SelectedStatus;
        public string SelectedStatus {
            get { return this._SelectedStatus; }
            set {
                Set(() => SelectedStatus, ref _SelectedStatus, value);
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

        private long _VendorRid;
        public long VendorRid {
            get { return this._VendorRid; }
            set {
                Set(() => VendorRid, ref _VendorRid, value);

            }
        }

        private GetVendorResult __VendorResultData;
        public GetVendorResult VendorResultData {
            get { return __VendorResultData; }
            set {
                Set(() => VendorResultData, ref __VendorResultData, value);
                RaisePropertyChanged("GetVendorResultData");
            }
        }

        private GetVendorResult __oldVendorResultData;

        private ObservableCollection<GetVendorLstResult> __VendorLstData;
        public ObservableCollection<GetVendorLstResult> VendorLstData {
            get { return __VendorLstData; }
            set { Set(() => VendorLstData, ref __VendorLstData, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return this.__isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.VENDORDTL;
            ModuleTitle = "VENDORDTL";
            TitleName = Lang.typeVENDORDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);


            VendorResultData = new GetVendorResult();
            __oldVendorResultData = new GetVendorResult();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadVendor(ParamIn.bRowID);
                    VendorRid = ParamIn.bRowID;
                    GetVendorResult temp = new GetVendorResult();
                    RollsMary.Share.Utils.CopyClassProperties(VendorResultData, ref temp);
                    __oldVendorResultData = temp;
                } else {
                    VendorResultData.wStatus = 'A';
                    __oldVendorResultData.wStatus = 'A';
                }
            } else {
                VendorResultData.wStatus = 'A';
                __oldVendorResultData.wStatus = 'A';
                SelectedStatus = "A";
            }
            LoadStatus();
            base.Preload();
        }

        private void LoadVendor(long pRowID) {
            try {

                GetVendorRt _rt = new GetVendorRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetVendorRp _u = _repository.GetVendor(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetVendorResult[] _lst = _u.wLst;
                        VendorResultData = _lst.FirstOrDefault();
                        VendorRid = _lst.FirstOrDefault().RowID;
                        SelectedStatus = VendorResultData.wStatus.ToString();
                        if (SelectedStatus == "T") {
                            IsActive = false;
                        }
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
            if (string.IsNullOrEmpty(VendorResultData.wCName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtChinsesName)));
                return false;
            } else if (string.IsNullOrEmpty(VendorResultData.wEName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtEnglishName)));
                return false;
            } else if (string.IsNullOrEmpty(VendorResultData.wTel)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTel)));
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
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Vendor Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        private bool SaveResults() {
            try {
                VendorResultData.RowID = VendorRid;
                VendorResultData.wStatus = Convert.ToChar(SelectedStatus);
                VendorResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                SetVendorRt _rt = new SetVendorRt();
                GetVendorResult[] _lst = new GetVendorResult[1];
                _lst[0] = VendorResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetVendorRp _rp = _repository.SetVendor(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Vendor Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        VendorResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        //if (ParamIn.bActionType == ActionType.INSERT) {
                        //    LoadVendor(_rp.wLst.FirstOrDefault().RowID);
                        // }
                    }
                    GetVendorResult temp = new GetVendorResult();
                    RollsMary.Share.Utils.CopyClassProperties(VendorResultData, ref temp);
                    __oldVendorResultData = temp;
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Vendor Details", ParamIn.bActionType.ToString(), ex.Message));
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
        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareVendorDtl();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        private bool CompareVendorDtl() {
            if (VendorResultData.wCName != __oldVendorResultData.wCName)
                return true;
            else if (VendorResultData.wEName != __oldVendorResultData.wEName)
                return true;
            else if (VendorResultData.wAddress != __oldVendorResultData.wAddress)
                return true;
            else if (VendorResultData.wGracePeriod != __oldVendorResultData.wGracePeriod)
                return true;
            else if (VendorResultData.wTel != __oldVendorResultData.wTel)
                return true;
            else if (SelectedStatus != __oldVendorResultData.wStatus.ToString())
                return true;

            return false;
        }
        #endregion
    }

}
