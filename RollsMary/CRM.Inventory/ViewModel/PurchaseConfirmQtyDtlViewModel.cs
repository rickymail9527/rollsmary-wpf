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
    /// CRM > 庫存 > 採購記錄 
    /// </summary>
    public class PurchaseConfirmQtyDtlViewModel : ViewModelBase {
        #region Clean up
        //Cleanup Action
        public override void Cleanup() {
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PurchaseConfirmQtyDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region private properties
        private IInventoryRepository _repository;
        private string LastCurrCode = "";
        private decimal LastFxRate = 0;
        private string OrgCurrCode = "";
        private decimal OrgFxRate = 0;
        private string OrgPurchaseStatus = "";
        #endregion private properties
        public PurchaseConfirmQtyDtlViewModel(IInventoryRepository pRepository) {
            _repository = pRepository;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PURCHASECONFIRMQTYDTL;
            ModuleTitle = "PURCHASECONFIRMQTYDTL";
            TitleName = Lang.typePURCHASECONFIRMQTYDTL_Core;
            base.Set_ViewModel();
        }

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
            GetPurchaseDtlLstResult result = pRecord as GetPurchaseDtlLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.wItemRid, bData = PurchaseResultData, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PURCHASECONFIRMQTYDTL };
            CreatePopup(typeof(PurchaseItemSerialLstView), "", _param, true, ActionType.UPDATE, true, false);
            LoadDtlLstData(CurrentRid);
        }
        #endregion



        private long _CurrentRid;
        public long CurrentRid {
            get { return this._CurrentRid; }
            set {
                Set(() => CurrentRid, ref _CurrentRid, value);

            }
        }

        private GetPurchaseResult __PurchaseResultData;
        public GetPurchaseResult PurchaseResultData {
            get { return __PurchaseResultData; }
            set {
                Set(() => PurchaseResultData, ref __PurchaseResultData, value);
                RaisePropertyChanged("GetPurchaseDtlResultData");
            }
        }

        private GetPurchaseDtlResult __PurchaseDtlResultData;
        public GetPurchaseDtlResult PurchaseDtlResultData {
            get { return __PurchaseDtlResultData; }
            set {
                Set(() => PurchaseDtlResultData, ref __PurchaseDtlResultData, value);
                RaisePropertyChanged("GetPurchaseDtlResultData");
            }
        }

        private ObservableCollection<GetPurchaseDtlLstResult> __PurchaseConfirmQtyDtlLstData;
        public ObservableCollection<GetPurchaseDtlLstResult> PurchaseConfirmQtyDtlLstData {
            get { return __PurchaseConfirmQtyDtlLstData; }
            set {
                Set(() => PurchaseConfirmQtyDtlLstData, ref __PurchaseConfirmQtyDtlLstData, value);
                RaisePropertyChanged("PurchaseConfirmQtyDtlLstData");
            }
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadDtlLstData(ParamIn.bRowID);
                    CurrentRid = ParamIn.bRowID;
                    PurchaseResultData = (GetPurchaseResult)ParamIn.bData;
                    ParamIn.bData = null;
                }
            } else {
                Set_CommandEnable(CommandLst.SaveCommand, false);
            }
            base.Preload();
        }

        private void LoadDtlLstData(long pRowID) {
            IsBusy = true;
            try {
                GetPurchaseDtlLstRt _rt = new GetPurchaseDtlLstRt() {
                    pPurchaseRid = pRowID,
                    pStatus = 'A',
                    pPageNum = 1,
                    pPageSize = 9999,
                    pLang = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetPurchaseDtlLstRp _u = _repository.GetPurchaseDtlLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetPurchaseDtlLstResult[] _lst = _u.wLst;
                        _u.wLst.ToList().ForEach(fe => fe.wConfirmQty = (fe.wIsSerialItem == 'Y' ? fe.wSerialItemCount : fe.wQty));
                        PurchaseConfirmQtyDtlLstData = new ObservableCollection<GetPurchaseDtlLstResult>(_lst);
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

        #region Command     

        public override bool Before_SaveCommand() {
            string _msg = "";
            if (!CheckValidItem(ref _msg)) {
                ShowMessage(DialogType.Caution, _msg);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {


                // remove exist details and would be ordered by next batch no. (means that product does not receive)
                PurchaseConfirmQtyDtlLstData.Where(q => q.wConfirmQty == 0).ToList().ForEach(fe => fe.RecordState = "D");

                // Generate New PO Details
                foreach (GetPurchaseDtlLstResult result in PurchaseConfirmQtyDtlLstData.Where(q => q.wBal > 0).ToList()) {
                    GetPurchaseDtlLstResult _rc = new GetPurchaseDtlLstResult();
                    _rc = Utils.CastWithPropertyNames<GetPurchaseDtlLstResult>(result);

                    _rc.RowID = 0;
                    _rc.wPurchaseRid = 0;
                    _rc.wConfirmQty = 0;
                    _rc.wQty = result.wBal;
                    _rc.wBal = 0;
                    _rc.RecordState = "I";
                    PurchaseConfirmQtyDtlLstData.Add(_rc);
                }

                // Update the final Qty in Details
                PurchaseConfirmQtyDtlLstData.Where(q => q.wBal > 0 && q.wConfirmQty > 0).ToList().ForEach(fe => { fe.RecordState = "U"; fe.wQty = fe.wConfirmQty; });

                ParamIn.bData = PurchaseConfirmQtyDtlLstData;
                ParamOut = ParamIn;
                Run_CloseCommand();

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Confirm Quantity Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion



        private bool CheckValidItem(ref string pMsg) {
            bool _rtn;
            bool _isAllCancel = true;
            _rtn = true;
            pMsg = "";
            foreach (GetPurchaseDtlLstResult result in PurchaseConfirmQtyDtlLstData) {
                if (result.wQty < result.wConfirmQty) {
                    pMsg = result.wItemName + "\r\n" + string.Format(Lang.msgNotAllowMoreThan, string.Concat(Lang.wConfirmQty), string.Concat(Lang.wQuantity));
                    _rtn = false;
                    break;
                } else if ((result.wQty - result.wConfirmQty) != result.wBal) {
                    pMsg = "System Error, (wQty - wConfirmQty) not match with wBal";
                    _rtn = false;
                    break;
                }

                if (result.wConfirmQty > 0) {
                    _isAllCancel = false;
                }
            }
            if (_isAllCancel && _rtn) {
                pMsg = string.Format(Lang.msgNotAllowAllInZero);
                _rtn = false;
            }
            return _rtn;
        }

    }

}
