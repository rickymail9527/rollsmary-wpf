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
    /// CRM > 庫存 > 貨品類別記錄 
    /// </summary>
    public class ItemCategoryDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ItemCategoryDtlViewModel>(TypeKey);
            /***************************************************************/
        }

        #region private properties
        private IInventoryRepository _repository;
        #endregion private properties
        public ItemCategoryDtlViewModel(IInventoryRepository pRepository) {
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

        private long _ItemCategoryRid;
        public long ItemCategoryRid {
            get { return this._ItemCategoryRid; }
            set {
                Set(() => ItemCategoryRid, ref _ItemCategoryRid, value);

            }
        }

        private GetItemCategoryResult __ItemCategoryResultData;
        public GetItemCategoryResult ItemCategoryResultData {
            get { return __ItemCategoryResultData; }
            set {
                Set(() => ItemCategoryResultData, ref __ItemCategoryResultData, value);
                RaisePropertyChanged("GetItemCategoryResultData");
            }
        }

        private GetItemCategoryResult __oldItemCategoryResultData;

        private ObservableCollection<GetItemCategoryLstResult> __ItemCategoryLstData;
        public ObservableCollection<GetItemCategoryLstResult> ItemCategoryLstData {
            get { return __ItemCategoryLstData; }
            set { Set(() => ItemCategoryLstData, ref __ItemCategoryLstData, value); }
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
            FunctionCd = ViewModelCode.ITEMCATEGORYDTL;
            ModuleTitle = "ITEMCATEGORYDTL";
            TitleName = Lang.typeITEMCATEGORYDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            ItemCategoryResultData = new GetItemCategoryResult {
                wCName = "",
                wEName = "",
                wStatus = 'A'
            };
            __oldItemCategoryResultData = new GetItemCategoryResult();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadItemCategory(ParamIn.bRowID);
                    ItemCategoryRid = ParamIn.bRowID;
                    GetItemCategoryResult temp = new GetItemCategoryResult();
                    RollsMary.Share.Utils.CopyClassProperties(ItemCategoryResultData, ref temp);
                    __oldItemCategoryResultData = temp;
                } else {
                    ItemCategoryResultData.wStatus = 'A';
                    __oldItemCategoryResultData.wStatus = 'A';
                }
            } else {
                SelectedStatus = "A";
            }
            LoadStatus();
            base.Preload();
        }

        private void LoadItemCategory(long pRowID) {
            try {

                GetItemCategoryRt _rt = new GetItemCategoryRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetItemCategoryRp _u = _repository.GetItemCategory(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetItemCategoryResult[] _lst = _u.wLst;
                        ItemCategoryResultData = _lst.FirstOrDefault();
                        ItemCategoryRid = _lst.FirstOrDefault().RowID;
                        SelectedStatus = ItemCategoryResultData.wStatus.ToString();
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
            if (string.IsNullOrEmpty(ItemCategoryResultData.wCName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtChinsesName)));
                return false;
            } else if (string.IsNullOrEmpty(ItemCategoryResultData.wEName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtEnglishName)));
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
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Item Category Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }


        private bool SaveResults() {
            try {
                ItemCategoryResultData.RowID = ItemCategoryRid;
                ItemCategoryResultData.wStatus = Convert.ToChar(SelectedStatus);
                ItemCategoryResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                SetItemCategoryRt _rt = new SetItemCategoryRt();
                GetItemCategoryResult[] _lst = new GetItemCategoryResult[1];
                _lst[0] = ItemCategoryResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetItemCategoryRp _rp = _repository.SetItemCategory(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Item Category Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ItemCategoryResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Item Category Details", ParamIn.bActionType.ToString(), ex.Message));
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
                IsDirty = CompareItemCategoryDtl();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        private bool CompareItemCategoryDtl() {
            if (ItemCategoryResultData.wCName != __oldItemCategoryResultData.wCName)
                return true;
            else if (ItemCategoryResultData.wEName != __oldItemCategoryResultData.wEName)
                return true;
            else if (SelectedStatus != __oldItemCategoryResultData.wStatus.ToString())
                return true;
            return false;
        }
        #endregion
    }

}
