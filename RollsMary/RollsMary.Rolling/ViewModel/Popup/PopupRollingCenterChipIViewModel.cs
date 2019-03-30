using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Rolling.ViewModel.Popup {
    public class PopupRollingCenterChipIViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcCustomerVM != null) {
                UcCustomerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupRollingCenterChipIViewModel>(TypeKey);
        }

        private RollingRepository _repository = new RollingRepository();
        private long? __UpdateAuthRid;

        
        private UcCustomerViewModel __ucCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (__ucCustomerVM == null) {
                    __ucCustomerVM = new UcCustomerViewModel() { ShowUpload = false, IsPopImage = false, IsDisplayImageRight = false };
                }
                return __ucCustomerVM;
            }
        }


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPROLLINGCHIPI;
            this.TitleName = Lang.typeChipTran_CHIPI;

            //TitleName = Lang.txtContactRecord;
            base.Set_ViewModel();
        }

        public override void Preload() {

            __PageAgentCodeIn = (((RollingTranModel)ParamIn).wAgentCodeIn);

            wAgentCodeIn = (((RollingTranModel)ParamIn).wAgentCodeIn);
            wTranNo = (((RollingTranModel)ParamIn).wTranNo);
            wAgentCardCodeDisplay = (((RollingTranModel)ParamIn).wAgentCardCodeDisplay);
            wAgentCName = (((RollingTranModel)ParamIn).wCName);
            wCurrCode = (((RollingTranModel)ParamIn).wCurrCode);
            wBatchGuid = (((RollingTranModel)ParamIn).wBatchGuid);
            wRemark = (((RollingTranModel)ParamIn).wAPlayRefNo);

            UcCustomerVM.wAgentCodeIn = (((RollingTranModel)ParamIn).wAgentCodeIn);

            base.Preload();
        }

        public override bool Before_SaveCommand() {


            if ((wCheckOutCashAmt == null || wCheckOutChipAmt == null)) {
                ShowMessage(DialogType.Warning, Lang.txtMsgLessThanZero);
                return false;
            }

            if ((wCheckOutCashAmt + wCheckOutChipAmt) <= 0 && wSuspend == 'N') {
                ShowMessage(DialogType.Warning, Lang.txtMsgLessThanZero);
                return false;
            }

            if (UcCustomerVM == null || string.IsNullOrEmpty(UcCustomerVM.wCustCName)) {
                ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wBorrower));
                return false;
            }

            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {

            SaveData();
            base.Run_SaveCommand();

        }

        public override void Run_SavePrintCommand() {
            if (Before_SaveCommand()) {
                SaveData(true);
                base.Run_SavePrintCommand();
            }
        }

        #region Data Binding
        private string __GuidType = "RCI"; // CRL | BRL | TRL |TBR



        private string _wTranNo;
        private string _wAgentCardCodeDisplay;


        private string _wAgentCodeIn;
        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
            }
        }

        public string wTranNo {
            get { return _wTranNo; }
            set {
                Set(() => wTranNo, ref _wTranNo, value);
            }
        }

        public string wAgentCardCodeDisplay {
            get { return _wAgentCardCodeDisplay; }
            set {
                Set(() => wAgentCardCodeDisplay, ref _wAgentCardCodeDisplay, value);
            }
        }



        private decimal? _wCheckOutCashAmt = null;
        public decimal? wCheckOutCashAmt {
            get { return _wCheckOutCashAmt; }
            set { Set(() => wCheckOutCashAmt, ref _wCheckOutCashAmt, value); }
        }

        private decimal? _wCheckOutChipAmt = null;
        public decimal? wCheckOutChipAmt {
            get { return _wCheckOutChipAmt; }
            set { Set(() => wCheckOutChipAmt, ref _wCheckOutChipAmt, value); }
        }


        private string _wAgentCName;
        public string wAgentCName {
            get { return _wAgentCName; }
            set { Set(() => wAgentCName, ref _wAgentCName, value); }
        }

        private char __wSuspend = 'N';
        public char wSuspend {
            get { return __wSuspend; }
            set { Set(() => wSuspend, ref __wSuspend, value); }
        }

        private string _wBatchGuid;
        public string wBatchGuid {
            get { return _wBatchGuid; }
            set {
                Set(() => wBatchGuid, ref _wBatchGuid, value);
            }
        }

        private string _wCurrCode;
        public string wCurrCode {
            get { return _wCurrCode; }
            set {
                Set(() => wCurrCode, ref _wCurrCode, value);
            }
        }

        private string _wRemark;
        public string wRemark {
            get { return _wRemark; }
            set {
                Set(() => wRemark, ref _wRemark, value);
            }
        }


        #endregion

        #region Function


        private async void SaveData(bool isPrint = false) {
            IsBusy = true;
            try {

                TransferModel pTM = new TransferModel();

                pTM.wMainCompNo = LoginInfo.wCompMainNo;
                pTM.wMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                pTM.wMainCounter = LoginInfo.wCounterMain;

                pTM.wCompNo = LoginInfo.wCompNo;
                pTM.wCageCodeIn = LoginInfo.wCageCodeIn;
                pTM.wCounter = LoginInfo.wCounter;

                pTM.wUpdBy = UpdateUserRid;
                pTM.wAuthBy = UpdateAuthRid;
                pTM.wAgentCodeIn = wAgentCodeIn;
                pTM.wCheckGuid = 'Y';


                pTM.wDepositor = wAgentCName;
                pTM.wFuncCd = FunctionCd;
                pTM.TransferDtl = new List<TransferModelDtl>();
                pTM.wSearchOverSea = 'N';
                pTM.wRemark = "";
                pTM.wSMSRemark = "";
                pTM.wRateBase = 'D';
                pTM.wCanVoid = 'Y';



                List<Share.Models.RollingCentreChipIModel> _RollingXML = new List<Share.Models.RollingCentreChipIModel>() {
                    new Share.Models.RollingCentreChipIModel() {
                        wBatchGuid = wBatchGuid,
                        wGuid = GenGuid(__GuidType),
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wRollTranNo = wTranNo,
                        wCurrCode = wCurrCode,
                        wAgentCodeIn = wAgentCodeIn,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wAuthBy = base.UpdateAuthRid ?? 0,
                        wChip = wCheckOutChipAmt ?? 0 ,
                        wCashChip = wCheckOutCashAmt ?? 0,
                        wSuspend = wSuspend,
                        wRemark=wRemark,
                        wCustomerRid = UcCustomerVM.wCustomerRID ?? 0,
                        wDepositor = UcCustomerVM.wCustCName
                    }
                };

                char _TryRun = 'Y';

                if ((wCheckOutCashAmt + wCheckOutChipAmt) == 0 && wSuspend == 'N') {
                    ShowMessage(DialogType.Warning, Lang.global_msgInputAmountError);
                    return;

                }

                SetRollingCentreChipIRt rt = new SetRollingCentreChipIRt() {

                    pRollingXML = _RollingXML.ToArray(),
                    pTryRun = _TryRun

                };


                SetRollingCentreChipIRp _rp = await _repository.SetRollingCentreChipIAsync(rt);


                if (_rp.ErrCode == 0) {

                    TransferCentreModel pTCM = new TransferCentreModel();
                    pTCM.pTM = pTM;




                    pTCM.TransferCentreResult = new System.Collections.ObjectModel.ObservableCollection<Base.BaseService.SetTransferCentreResult>();

                    if (_rp.wLst != null)
                        _rp.wLst.ToList().ForEach(e => {
                            Base.BaseService.SetTransferCentreResult _castedResult = e.CastWithPropertyNames<Base.BaseService.SetTransferCentreResult>();
                            _castedResult.wCName = e.wCname;
                            _castedResult.wCardCode = e.wCardCode;
                            _castedResult.wRolling = -e.wRolling;
                            _castedResult.wKey = e.wKey;
                            pTCM.TransferCentreResult.Add(_castedResult);
                        });

                    pTCM.bData = _RollingXML[0];
                    bool rtn = CreatePopup(typeof(RollsMary.Rolling.View.Popup.PopupRollingTransferCentreView), "COUNTERROLLINGCHECKOUT", pTCM);

                    pTCM.pTM.wAuthBy = __UpdateAuthRid;


                    if (rtn) {
                        rt.pTryRun = 'N';
                        SetRollingCentreChipIRp _rp_Confirm = await _repository.SetRollingCentreChipIAsync(rt);
                        if (_rp_Confirm.ErrCode == 0) {
                            SendSMSCentre(_rp_Confirm.wGUID);
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                            if (isPrint) {
                                if (pTCM.TransferCentreResult != null && pTCM.TransferCentreResult.Count > 0) {
                                    //方法裏有close

                                    await BaseSinglePrint(_rp_Confirm.wLst.FirstOrDefault().RowID ?? -1, TransferType.CHIP.ToString());

                                }
                            }
                            //else {
                            //   Run_CloseCommand(_RtnResult);
                            //}


                            PopupClose(true);
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp_Confirm.msg);
                        }

                    } else {
                        ShowMessage(DialogType.Information, Lang.global_btnCancel);
                    }

                    //PopupClose(true);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                }

            } finally {
                IsBusy = false;

            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success)
                __UpdateAuthRid = ((TransferCentreModel)pRtn).pTM.wAuthBy;
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        #endregion




    }

}
