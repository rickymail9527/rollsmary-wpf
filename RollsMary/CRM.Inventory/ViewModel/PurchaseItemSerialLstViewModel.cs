using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Threading.Tasks;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {
    public class PurchaseItemSerialLstViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PurchaseItemSerialLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IInventoryRepository __repository;

        private long __purchaseRid;
        public string __lotNo;
        private long __itemRid;
        #endregion

        #region PROPERTY
        private ObservableCollection<GetItemSerialLstByItemResult> __purchaseItemSerialLst;
        public ObservableCollection<GetItemSerialLstByItemResult> PurchaseItemSerialLst {
            get { return __purchaseItemSerialLst; }
            set { Set(() => PurchaseItemSerialLst, ref __purchaseItemSerialLst, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editCommand;
        public ICommand EditCommand {
            get { return __editCommand ?? (__editCommand = new RelayCommand<GetItemSerialLstByItemResult>(Edit)); }
        }

        private ICommand __removeCommand;
        public ICommand RemoveCommand {
            get { return __removeCommand ?? (__removeCommand = new RelayCommand<GetItemSerialLstByItemResult>(Remove)); }
        }
        #endregion

        #region CONSTRUCTOR
        public PurchaseItemSerialLstViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PURCHASEITEMSERIALLST;
            ModuleTitle = "PURCHASEITEMSERIALLST";
            TitleName = Lang.typePURCHASEITEMSERIALLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            var _purchaseResult = ParamIn.bData as GetPurchaseResult;

            __purchaseRid = _purchaseResult.RowID;
            __lotNo = _purchaseResult.wLotNo;
            __itemRid = ParamIn.bRowID;

            await LoadPurchaseItemSerial(__purchaseRid, __itemRid);

            this.IsActive = ParamIn.bActionType == ActionType.UPDATE;

            if (!this.IsActive) {
                Set_CommandEnable(CommandLst.SaveCommand, false);
            }

            this.IsBusy = false;
            base.Preload();
        }

        public override async void Run_AddCommand() {
            var _lotNo = this.__lotNo;

            if (_lotNo.Split('-').Length > 1) {
                _lotNo = _lotNo.Substring(_lotNo.IndexOf('-') + 1);
            }

            var _param = new ModelBase() {
                bRowID = __itemRid,
                bRefNo = _lotNo,
                bPageActionType = "PurchaseItemSerialDetail",
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.PURCHASEITEMSERIALLST
            };
            _param.bData = new GetPurchaseDtlResult { wItemRid = __itemRid, wPurchaseRid = __purchaseRid };

            CreatePopup(typeof(PurchaseItemSerialDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

            this.IsBusy = true;
            await LoadPurchaseItemSerial(__purchaseRid, __itemRid);
            this.IsBusy = false;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "DELETE":
                    OnDeletePurchaseItemSerial(pParam.bData as GetItemSerialLstByItemResult);
                    break;
            }
        }
        #endregion

        #region PRIVATE FUNCTION
        private async void Edit(GetItemSerialLstByItemResult result) {
            var _lotNo = this.__lotNo;

            if (_lotNo.Split('-').Length > 1) {
                _lotNo = _lotNo.Substring(_lotNo.IndexOf('-') + 1);
            }

            var _param = new ModelBase() {
                bRowID = result.RowID,
                bRefNo = _lotNo,
                bPageActionType = "PurchaseItemSerialDetail",
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.PURCHASEITEMSERIALLST
            };
            _param.bData = new GetPurchaseDtlResult { wItemRid = __itemRid, wPurchaseRid = __purchaseRid };

            CreatePopup(typeof(PurchaseItemSerialDtlView), string.Empty, _param, true, ActionType.UPDATE, true, false);

            this.IsBusy = true;
            await LoadPurchaseItemSerial(__purchaseRid, __itemRid);
            this.IsBusy = false;
        }

        private void Remove(GetItemSerialLstByItemResult result) {
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
        }

        private async void OnDeletePurchaseItemSerial(GetItemSerialLstByItemResult result) {
            try {
                var pUpdBy = base.UpdateUserRid ?? 0;
                // 如果沒有經手人，拋出異常
                if (pUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var _rt = new SetItemSerialRt {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pLst = new[] {
                    new GetItemSerialResult {
                        RowID = result.RowID,
                        wPurchaseRid = result.wPurchaseRid,
                        wItemRid = result.wItemRid,
                        wLotNo = result.wLotNo,
                        wSerialNo = result.wSerialNo,
                        wStatus = 'T',
                        wCrtBy = result.wCrtBy,
                        wCrtDt = result.wCrtDt,
                        wUpdBy = pUpdBy,
                        wUpdDt = DateTime.Now,
                        RecordState = "D"
                    }
                };

                var _rp = await Task.Run(() => __repository.SetItemSerial(_rt));
                if (_rp?.msg == "OK") {
                    await this.LoadPurchaseItemSerial(__purchaseRid, __itemRid);

                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                } else {
                    if (_rp != null)
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Item Serial", "DELETE", _rp.msg));
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Item Serial", "DELETE", e.Message));
            } finally {
                IsBusy = false;
            }
        }

        private async Task LoadPurchaseItemSerial(long pPurchaseRid, long pItemRid) {
            try {
                var _rt = new GetItemSerialLstByItemRt() {
                    pPurchaseRid = pPurchaseRid,
                    pItemRid = pItemRid,
                    pStatus = 'A',
                    pPageNum = 1,
                    pPageSize = int.MaxValue,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.GetItemSerialLstByItem(_rt));
                if (_rp?.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        PurchaseItemSerialLst = new ObservableCollection<GetItemSerialLstByItemResult>(_rp.wLst);
                    }
                } else {
                    if (_rp != null)
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + e.Message);
            }
        }
        #endregion
    }
}