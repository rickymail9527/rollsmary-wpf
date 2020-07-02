using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {

    /// <summary>
    /// CRM > 庫存 > 採購記錄 > 採購產品記錄 
    /// </summary>
    public class PurchaseItemSerialLstViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PurchaseItemSerialLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IInventoryRepository _repository;
        private long ItemRid;
        private long PurchaseRid;
        #endregion private properties
        public PurchaseItemSerialLstViewModel(IInventoryRepository pRepository) {
            _repository = pRepository;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PURCHASEITEMSERIALLST;
            ModuleTitle = "PURCHASEITEMSERIALLST";
            TitleName = Lang.typePURCHASEITEMSERIALLST_Core;
            base.Set_ViewModel();
        }

        private ObservableCollection<Option> __ItemLst;
        public ObservableCollection<Option> ItemLst {
            get { return this.__ItemLst; }
            set {
                Set(() => ItemLst, ref __ItemLst, value);
                RaisePropertyChanged("ItemLst");
            }
        }

        private long _ItemDtlRid;
        public long ItemDtlRid {
            get { return this._ItemDtlRid; }
            set {
                Set(() => ItemDtlRid, ref _ItemDtlRid, value);

            }
        }

        private GetPurchaseResult __PurchaseResultData;
        public GetPurchaseResult PurchaseResultData {
            get { return __PurchaseResultData; }
            set {
                Set(() => PurchaseResultData, ref __PurchaseResultData, value);
                RaisePropertyChanged("PurchaseResultData");
            }
        }

        private GetPurchaseDtlResult __PurchaseDtlResultData;
        public GetPurchaseDtlResult PurchaseDtlResultData {
            get { return __PurchaseDtlResultData; }
            set {
                Set(() => PurchaseDtlResultData, ref __PurchaseDtlResultData, value);
                RaisePropertyChanged("PurchaseDtlResultData");
            }
        }

        private ObservableCollection<GetItemSerialLstByItemResult> __PurchaseItemSerialLstByItemData;
        public ObservableCollection<GetItemSerialLstByItemResult> PurchaseItemSerialLstByItemData {
            get { return __PurchaseItemSerialLstByItemData; }
            set { Set(() => PurchaseItemSerialLstByItemData, ref __PurchaseItemSerialLstByItemData, value); }
        }


        #region NewCommand
        private ICommand __newDtlCmd;
        public ICommand NewDtlCmd {
            get {
                if (__newDtlCmd == null) {
                    __newDtlCmd = new RelayCommand(() => NewItemDtl());
                }
                return __newDtlCmd;
            }
        }
        private void NewItemDtl() {
            string _lotNo = PurchaseResultData.wLotNo;
            string[] _strArr = _lotNo.Split('-');
            if (_strArr.Count() > 1) {
                _lotNo = _lotNo.Substring(_lotNo.IndexOf('-') + 1, _lotNo.Length - _lotNo.IndexOf('-') - 1);
            }
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PURCHASEITEMSERIALLST };
            _param.bPageActionType = "PurchaseItemSerialDetail";
            _param.bData = PurchaseDtlResultData;
            _param.bRefNo = _lotNo;
            _param.bRowID = ItemRid;

            CreatePopup(typeof(PurchaseItemSerialDtlView), "", _param, true, ActionType.INSERT, true, false);
            LoadLstData(PurchaseRid, ItemRid);
        }
        #endregion

        #region EditCommand
        private ICommand __editGrid;
        public ICommand editGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return __editGrid;
            }
        }
        private void EditData(object pRecord) {
            string _lotNo = PurchaseResultData.wLotNo;
            string[] _strArr = _lotNo.Split('-');
            GetItemSerialLstByItemResult result = pRecord as GetItemSerialLstByItemResult;

            if (_strArr.Count() > 1) {
                _lotNo = _lotNo.Substring(_lotNo.IndexOf('-') + 1, _lotNo.Length - _lotNo.IndexOf('-') - 1);
            }
            ModelBase _param = new ModelBase() {
                bRowID = result.RowID,
                bData = PurchaseDtlResultData,
                bRefNo = _lotNo,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.PURCHASEITEMSERIALLST
            };
            CreatePopup(typeof(PurchaseItemSerialDtlView), "", _param, true, ActionType.UPDATE, true, false);
            LoadLstData(PurchaseRid, ItemRid);
        }
        #endregion

        #region DelCommand
        private ICommand __delGrid;
        public ICommand delGrid {
            get {
                if (__delGrid == null) {
                    __delGrid = new RelayCommand<object>((param) => DelData(param));
                }
                return __delGrid;
            }
        }
        private void DelData(object pRecord) {
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
        }
        #endregion
        #region AddCommand
        public override void Run_AddCommand() {
            NewItemDtl();
            base.Run_AddCommand();
        }
        #endregion
        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    PurchaseRid = ((GetPurchaseResult)ParamIn.bData).RowID;
                    ItemRid = ParamIn.bRowID;
                    LoadLstData(PurchaseRid, ItemRid);
                    PurchaseResultData = (GetPurchaseResult)ParamIn.bData;

                    // Clone Data 
                    PurchaseDtlResultData = Utils.CastWithPropertyNames<GetPurchaseDtlResult>(PurchaseResultData);
                    PurchaseDtlResultData.wPurchaseRid = PurchaseRid;
                    PurchaseDtlResultData.wItemRid = ItemRid;
                }
            }
            base.Preload();
        }
        #region Command

        #endregion




        private void LoadLstData(long pPurchaseRid, long pItemRid) {
            IsBusy = true;
            try {
                GetItemSerialLstByItemRt _rt = new GetItemSerialLstByItemRt() {
                    pLangCd = LoginInfo.wUsrSysLang,
                    pItemRid = pItemRid,
                    pPurchaseRid = (long)pPurchaseRid,
                    pStatus = 'A',
                    pPageNum = 1,
                    pPageSize = 9999,
                    bIp = LoginInfo.wCurrentIp
                };
                GetItemSerialLstByItemRp _u = _repository.GetItemSerialLstByItem(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst?.Length > 0) {
                        GetItemSerialLstByItemResult[] _lst = _u.wLst;
                        PurchaseItemSerialLstByItemData = new ObservableCollection<GetItemSerialLstByItemResult>(_lst);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "DELETE":
                    DelItemSerial(pParam.bData);
                    LoadLstData(PurchaseRid, ItemRid);
                    break;
            }
        }
        #endregion

        #region Del Record
        private void DelItemSerial(object pRecord) {
            IsBusy = true;
            try {
                GetItemSerialLstByItemResult _result = pRecord as GetItemSerialLstByItemResult;
                _result.wUpdDt = System.DateTime.Now;
                _result.wUpdBy = (long)base.UpdateUserRid;
                _result.wCrtBy = (long)base.UpdateUserRid;
                _result.RecordState = "D";

                SetItemSerialRt _setRt = new SetItemSerialRt();
                GetItemSerialResult[] _lst = new GetItemSerialResult[1];
                _lst[0] = Utils.CastWithPropertyNames<GetItemSerialResult>(_result);
                _setRt.pLst = _lst;
                _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                _setRt.bIp = LoginInfo.wCurrentIp;

                SetItemSerialRp _setRp = _repository.SetItemSerial(_setRt);

                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Item Serial List- Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Purchase Item Serial List- Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        #endregion
    }

}
