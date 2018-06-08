using GalaSoft.MvvmLight.Command;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Place.ViewModel {

    public class PlaceCheckoutViewModel : Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PlaceCheckoutViewModel>(TypeKey);
        }

        #region private properties

        private IPlaceRepository __repository;

        #endregion private properties

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PLACE_CHECKOUT;
            SetDtlTitleName(Lang.typePLACE_CHECKOUT_Core);
            base.Set_ViewModel();
        }

        //Constructor
        public PlaceCheckoutViewModel(IPlaceRepository pRepository) {
            __repository = pRepository;
        }



        #region getters and setters
        private RelayCommand __checkoutCommand;

        public RelayCommand CheckoutCommand {
            get {
                if (__checkoutCommand == null) {
                    __checkoutCommand = new RelayCommand(OnCheckoutCommand);
                }
                return __checkoutCommand;
            }
        }

        private string _PlaceVer = "V1";
        public string PlaceVer {
            get {
                return _PlaceVer;
            }
            set {
                _PlaceVer = value;
            }
        }

        private GetRollTranInForPlaceByCageResult __rollTranData;

        public GetRollTranInForPlaceByCageResult RollTranData {
            get {
                return __rollTranData;
            }
            set {
                __rollTranData = value;
                RaisePropertyChanged("AgentDisplay");
            }
        }

        private GetRollTranInForPlaceByCageV2Result __rollTranDataV2;
        public GetRollTranInForPlaceByCageV2Result RollTranDataV2 {
            get {
                return __rollTranDataV2;
            }
            set {
                __rollTranDataV2 = value;
                RaisePropertyChanged("AgentDisplay");
            }
        }

        public string __AgentDisplay = "";
        public string AgentDisplay {
            get {
                if (RollTranData != null) {
                    return RollTranData.wAgentCardCode + " " + RollTranData.wCName;
                } else if (RollTranDataV2 != null) {
                    return RollTranDataV2.wAgentCardCode + " " + RollTranDataV2.wCName;
                } else {
                    return "";
                }

            }
        }


        public decimal? __winLoseAmt = decimal.Zero;

        public decimal? WinLoseAmt {
            get {
                return __winLoseAmt;
            }
            set { Set(() => WinLoseAmt, ref __winLoseAmt, value); }
        }

        #endregion getters and setters

        #region public functions

        public override void Run_SaveCommand() {
            base.Run_SaveCommand();
        }

        public override void Preload() {

            if (ParamIn.bData is GetRollTranInForPlaceByCageResult) {
                RollTranData = ParamIn.bData as GetRollTranInForPlaceByCageResult;
                GetCustTotalWinLossByRollTranNo(RollTranData.wTranNo);
            }
            //GetCustTotalWinLossByRollTranNo(RollTranData.wTranNo);

            if (ParamIn.bData is GetRollTranInForPlaceByCageV2Result) {
                RollTranDataV2 = ParamIn.bData as GetRollTranInForPlaceByCageV2Result;
                GetCustTotalWinLossByRollTranNo(RollTranDataV2.wTranNo);
            }

            base.Preload();
        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }

        private void OnCheckoutCommand() {
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), null, this.FunctionCd);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            SaveData();
            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }

        #endregion public functions

        #region private functions

        private async void SaveData() {
            //SetPlaceQuitRollTranRp _rp = await __repository.SetPlaceQuitRollTran(RollTranData.wTranNo, WinLoseAmt, this.UpdateUserRid);
            long _offlineTranRID = 0; // RollsMary 3.5 offline tran RID
            int _offlineTranMaxSeq = 0; // RollsMary 3.5 offline tran dtl sequence

            SetPlaceQuitRollTranRt _rt = new SetPlaceQuitRollTranRt() {
                bCageCodeIn = LoginInfo.wCageCodeIn,
                bMainCompNo = LoginInfo.wCompMainNo,
                pCompNo = LoginInfo.wCompNo,
                pCustWinLoss = WinLoseAmt,
                pUpdBy = this.UpdateUserRid,
                bIsOffline = LoginInfo.wIsOffline
            };

            SetPlaceQuitRollTranRp _rp = new SetPlaceQuitRollTranRp();
            if (ParamIn.bData is GetRollTranInForPlaceByCageV2Result) {
                _rt.pRollTranTranNo = RollTranDataV2.wTranNo;
                _rp = await __repository.SetPlaceQuitRollTran(_rt);
            } else {
                _rt.pRollTranTranNo = RollTranData.wTranNo;
                _rp = await __repository.SetPlaceQuitRollTran(_rt);
            }

            if (_rp.msg == "" || _rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                BaseSetOfflineInfo(OFFLINE_TRAN_MAIN_TYPE.PLACEIN, OFFLINE_TRAN_METHOD.SETPLACEQUITROLLTRAN, string.Empty, _rt, 'N', ref _offlineTranRID, ref _offlineTranMaxSeq);

                //Set OfflineTran Completed
                BaseSetOfflineTranCompleted((long)_offlineTranRID);

                base.Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
            }
        }

        private void GetCustTotalWinLossByRollTranNo(string pRollTranNo) {
            try {
                //GetCustTotalWinLossByRollTranNo_PLACERp _rp = __repository.GetCustTotalWinLossByRollTranNo_PLACE(pRollTranNo);

                //if ((_rp.msg == "" || _rp.msg == "OK") && _rp.wRecordCount > 0) {

                //    WinLoseAmt = _rp.wData.wTotWinLoss ?? 0;
                //}
                List<GetCustWinLossTranByCustomerResult> _custWinLossLst = new List<GetCustWinLossTranByCustomerResult>();
                GetCustWinLossTranByCustomerRp _custWinLossRp = __repository.GetCustWinLossTranByCustomer(new GetCustWinLossTranByCustomerRt() { pRollTranNo = pRollTranNo, pRowID = 0, pCustomerRid = 0 });
                if (_custWinLossRp != null && _custWinLossRp.msg == "OK")
                    _custWinLossLst = _custWinLossRp.wLst.ToList();
                foreach (GetCustWinLossTranByCustomerResult winLossResult in _custWinLossLst) {
                    WinLoseAmt += (decimal)winLossResult.wWinLoss;
                }
            } catch (Exception ex) {
                throw ex;
            }
        }


        #endregion private functions
    }
}