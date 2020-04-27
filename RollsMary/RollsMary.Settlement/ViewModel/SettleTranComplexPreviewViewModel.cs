using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;

namespace RollsMary.Settlement.ViewModel {
    public class SettleTranComplexPreviewViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleTranComplexPreviewViewModel>(TypeKey);
        }

        private ISettlementRepository __repository;

        public SettleTranComplexPreviewViewModel(ISettlementRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SETTLETRANCOMPLEXPREVIEW;

            ModuleTitle = Lang.typeSettleTranComplexPreview_Core;
            TitleName = Lang.typeSettleTranComplexPreview_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (PageActionType == ActionType.EDIT) {
                LoadSettleTranPaid();
            } else if (PageActionType == ActionType.DELETE) {
                LoadRollBack();
            }

            base.Preload();
        }

        private async void LoadSettleTranPaid() {
            try {
                IsBusy = true;

                Model.SettleComplexPreviewModel _pModel = ((Model.SettleComplexPreviewModel)ParamIn);
                SetSettleTranPaidRt _pRt = new SetSettleTranPaidRt();
                _pRt.pSettleTranMgmDtlLst = _pModel.SettleTranMgmLst.ToArray();
                _pRt.pTryRun = _pModel.TryRun;
                _pRt.pIsTransfer = _pModel.LineGrp == "" ? 'Y' : 'N';
                _pRt.pSettleTranGuid = _pModel.Guid;
                _pRt.pStoreCard = _pModel.StoreCard;
                _pRt.pSettleMth = _pModel.SettleMth;
                _pRt.pDepositor = _pModel.Depositor;
                _pRt.pCustomerRid = _pModel.CustomerRid ?? 0;
                _pRt.pRemark = _pModel.Remark;
                _pRt.pUpdBy = base.UpdateUserRid ?? 0;
                _pRt.pAuthBy = base.UpdateAuthRid ?? 0;
                _pRt.pCentralUpdBy = _pModel.CentralUpdBy ?? 0;
                _pRt.pIVRAuthBy = SysInfo.IVR.wCheckAgentCodeIn;
                _pRt.pIVRAuthDt = SysInfo.IVR.wExpireDateTime;
                _pRt.bMainCompNo = LoginInfo.wCompMainNo;
                _pRt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                _pRt.bNonceToken = "";
                _pRt.pIsSettleCurExp = _pModel.IsSettleCurExp;
                _pRt.pGUID = _pModel.TransferGuid;

                SetSettleTranComplexRp _u = await __repository.SetSettleTranPaidAsync(_pRt);
                if (_u.wRecordCount > 0) {
                    if (_pModel.TryRun == 'Y') {
                        SettleTranPaidData = new ObservableCollection<SetSettleTranPaidResult>(_u.wTranPaidLst);

                        List<SettleTranPreview> _uLst = new List<SettleTranPreview>();
                        foreach (SetSettleTranPaidResult _tmpData in SettleTranPaidData) {
                            _uLst.Add(new SettleTranPreview() {
                                wCompCName = _tmpData.wCompCName,
                                wTranType = _tmpData.wTranType,
                                wAgentCode = _tmpData.wTranAgentCode,
                                wCurrCode = _tmpData.wCurrCode,
                                wAmount = _tmpData.wAmount ?? 0,
                                wAmountHKD = _tmpData.wAmountHKD ?? 0,
                                wSysRemark = _tmpData.wSysRemark,
                                wRemark = _tmpData.wRemark,
                                wAgentCode_Display = _tmpData.wTranAgentCode_Display
                            });
                        }

                        SettleTranPreviewData = new ObservableCollection<SettleTranPreview>(_uLst);
                    } else {

                        ParamOut = new ModelBase() { bRowID = base.UpdateUserRid ?? 0 };
                        Run_CloseCommand(PopupResultType.Success);
                    }
                } else {
                    if (_u.ErrCode == 0) {
                        ShowMessage(DialogType.Error, Lang.txtMsgNoRecord);
                    } else {
                        ShowMessage(DialogType.Error, _u.msg);
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadRollBack() {
            try {
                IsBusy = true;
                Model.SettleComplexPreviewModel _pModel = ((Model.SettleComplexPreviewModel)ParamIn);
                Base.BaseService.SetTransferCentreRollBackRt _pRt = new Base.BaseService.SetTransferCentreRollBackRt();
                _pRt.bMainCompNo = LoginInfo.wCompMainNo;
                _pRt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                _pRt.bMainCounter = LoginInfo.wCounterMain;
                _pRt.pTryRun = _pModel.TryRun;
                _pRt.pIsTransfer = _pModel.LineGrp == "" ? 'Y' : 'N';
                _pRt.pRollBackGUID = _pModel.RollBackGUID;
                _pRt.pRemark = _pModel.Remark;
                _pRt.pType = _pModel.Type;
                _pRt.pUpdBy = base.UpdateUserRid ?? 0;
                _pRt.pAuthBy = base.UpdateAuthRid ?? 0;
                _pRt.bNonceToken = "";

                Base.BaseService.SetTransferCentreRollBackRp _u = await Set_TransferCentreRollBackAsync(_pRt);
                if (_u.wRecordCount > 0) {
                    if (_pModel.TryRun == 'Y') {
                        RollBackData = new ObservableCollection<Base.BaseService.SetTransferCentreRollBackResult>(_u.wRollBackLst);

                        List<SettleTranPreview> _uLst = new List<SettleTranPreview>();
                        foreach (Base.BaseService.SetTransferCentreRollBackResult _tmpData in RollBackData) {
                            _uLst.Add(new SettleTranPreview() {
                                wCompCName = _tmpData.wCompCName,
                                wTranType = _tmpData.wTranType,
                                wAgentCode = _tmpData.wTranAgentCode,
                                wCurrCode = _tmpData.wCurrCode,
                                wAmount = _tmpData.wAmount ?? 0,
                                wAmountHKD = _tmpData.wAmountHKD ?? 0,
                                wSysRemark = _tmpData.wSysRemark,
                                wRemark = _tmpData.wRemark,
                                wAgentCode_Display = _tmpData.wTranAgentCode_Display
                            });
                        }

                        SettleTranPreviewData = new ObservableCollection<SettleTranPreview>(_uLst);
                    } else {
                        ParamOut = new ModelBase() { bRowID = base.UpdateUserRid ?? 0 };
                        Run_CloseCommand(PopupResultType.Success);
                    }
                } else {
                    if (_u.ErrCode == 0) {
                        ShowMessage(DialogType.Error, Lang.txtMsgNoRecord);
                    } else {
                        ShowMessage(DialogType.Error, _u.msg);
                    }

                }
            } finally {
                IsBusy = false;
            }
        }

        #region Command
        //protected RelayCommand __SubmitCommand;        
        //public RelayCommand SubmitCommand {
        //    get {
        //        return __SubmitCommand ??
        //               (__SubmitCommand =
        //                   new RelayCommand(Submit)
        //               );
        //    }
        //}

        //protected RelayCommand __CancelCommand;
        //public RelayCommand CancelCommand {
        //    get {
        //        return __CancelCommand ??
        //               (__CancelCommand =
        //                   new RelayCommand(() => PopupClose(false))
        //               );
        //    }
        //}

        public override bool Before_SaveCommand() {
            __PageAgentCodeIn = ((Model.SettleComplexPreviewModel)ParamIn).bAgentCodeIn;
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion

        #region Data Binding

        private ObservableCollection<SetSettleTranPaidResult> __SettleTranPaidData;

        public ObservableCollection<SetSettleTranPaidResult> SettleTranPaidData { get { return __SettleTranPaidData; } set { Set(() => SettleTranPaidData, ref __SettleTranPaidData, value); } }

        private ObservableCollection<Base.BaseService.SetTransferCentreRollBackResult> __RollBackData;

        public ObservableCollection<Base.BaseService.SetTransferCentreRollBackResult> RollBackData { get { return __RollBackData; } set { Set(() => RollBackData, ref __RollBackData, value); } }

        private ObservableCollection<SettleTranPreview> __SettleTranPreviewData;

        public ObservableCollection<SettleTranPreview> SettleTranPreviewData { get { return __SettleTranPreviewData; } set { Set(() => SettleTranPreviewData, ref __SettleTranPreviewData, value); } }

        #endregion

        #region Function

        private void Submit() {
            ((Model.SettleComplexPreviewModel)ParamIn).TryRun = 'N';
            if (PageActionType == ActionType.EDIT) {
                Check_ActionCodeProcess("UPDATE", ParamIn, ViewModelCode.SETTLEREMARKCOMPLEXDTL);
            } else if (PageActionType == ActionType.DELETE) {
                Check_ActionCodeProcess("DELETE", ParamIn, ViewModelCode.SETTLEREMARKCOMPLEXDTL);
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            //((SetBPlayExchangeRt)pParam.bRt).pUpdBy = UpdateUserRid ?? 0;

            //switch (pFunctionCd) {
            //    case ViewModelCode.BPLAY_EXCHANGE:

            //        SetBPlayExchangeRp _u = __repository.SetBPlayExchange((SetBPlayExchangeRt)pParam.bRt);
            //        if (_u.ErrCode == 0) {
            //            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            //            Run_CloseCommand(PopupResultType.Success);
            //        } else {
            //            ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
            //        }

            //        break;
            //}
        }

        private void SaveData() {
            ((Model.SettleComplexPreviewModel)ParamIn).TryRun = 'N';
            if (PageActionType == ActionType.EDIT) {
                this.LoadSettleTranPaid();
            } else if (PageActionType == ActionType.DELETE) {
                this.LoadRollBack();
            }
        }
        #endregion



        public class SettleTranPreview {
            public string wCompCName { get; set; }

            public string wTranType { get; set; }

            public string wAgentCode { get; set; }

            public string wCurrCode { get; set; }

            public decimal wAmount { get; set; }

            public decimal wAmountHKD { get; set; }

            public string wSysRemark { get; set; }

            public string wRemark { get; set; }

            public string wAgentCode_Display { get; set; }
        }
    }

}