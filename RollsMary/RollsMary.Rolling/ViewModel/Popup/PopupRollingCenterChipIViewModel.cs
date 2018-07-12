using RollsMary.Base.Model;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Rolling.ViewModel.Popup {
    public class PopupRollingCenterChipIViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupRollingCenterLeaveViewModel>(TypeKey);
        }

        private RollingRepository _repository = new RollingRepository();
        private long? __UpdateAuthRid;


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPROLLINGCHIPI;
            this.TitleName = Lang.typeChipTran_CHIPI;

            //TitleName = Lang.txtContactRecord;
            base.Set_ViewModel();
        }

        public override void Preload() {

            __PageAgentCodeIn = (((RollingTranModel)ParamIn).wAgentCodeIn);

            wRollingKey = (((RollingTranModel)ParamIn).wRollingKey);
            wAgentCodeIn = (((RollingTranModel)ParamIn).wAgentCodeIn);
            wTranNo = (((RollingTranModel)ParamIn).wTranNo);
            wAgentCardCodeDisplay = (((RollingTranModel)ParamIn).wAgentCardCodeDisplay);
            wAgentCName = (((RollingTranModel)ParamIn).wCName);
            __wAgentCode_Display = (((RollingTranModel)ParamIn).wAgentCode_Display);
            __wAgentCode = (((RollingTranModel)ParamIn).wAgentCode);
            __wshowType = (((RollingTranModel)ParamIn).wShowType);
            wCurrCode = (((RollingTranModel)ParamIn).wCurrCode);
            __CName = (((RollingTranModel)ParamIn).wCName);
            _wBatchGuid = (((RollingTranModel)ParamIn).wBatchGuid);
            //wSuspend = (((RollingTranModel)ParamIn).wSuspend);
            //GetAgentIOUList(wAgentCodeIn, ((RollingTranModel)ParamIn).wRareType, __wCurrCode, ((RollingTranModel)ParamIn).wUsedIOU);

            // GetAgentIOUList("1000010180", 'D', "HKD", ((RollingTranModel)ParamIn).wUsedIOU);
            base.Preload();
        }

        public override bool Before_SaveCommand() {


            if ((wCheckOutCashAmt + wCheckOutChipAmt) <= 0) {
                ShowMessage(DialogType.Warning, Lang.txtMsgLessThanZero);
                return false;
            }

            //if ((wTableCheckOutAmt == null || wTips == null) && __wshowType == "BG") {
            //    ShowMessage(DialogType.Caution, Lang.global_msgMissData);
            //    return false;
            //}


            //if ((wCheckOutCashAmt + wCheckOutChipAmt) != wTableCheckOutAmt) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgInfoNotEqualCheckOut);
            //    return false;
            //}

            //if ((wChipCardAmt + wChipIAmt + wDrawCashAmt + wReturnMAmt) != wTableCheckOutAmt) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgInfoNotEqualRollSource);
            //    return false;
            //}

            //decimal SumIOU_used = 0;
            //decimal SumIOU_other = 0;
            //SumIOU_used = IOULst_Using.Where(x => x.wIsSelected == true).Sum(x => x.wAmount);
            //SumIOU_other = OtherIOULst.Where(x => x.wIsSelected == true).Sum(x => x.wAmount);

            //if ((SumIOU_used + SumIOU_other) != wReturnMAmt) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgInfoNotEqualReturnM);
            //    return false;
            //}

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
        private string __GuidType = "STC"; // CRL | BRL | TRL |TBR
        private string __wshowType;
        private string __wAgentCode;
        private string __wAgentCode_Display;
        private string __wCurrCode;
        private string __CName;

        private string _wAgentCodeIn;
        private string _wTranNo;
        private string _wAgentCardCodeDisplay;
        private string _wRollTranStatus;
        private decimal _wRollingKey = 0;
        private decimal? _wTableCheckOutAmt = null;
        private decimal? _wTips = null;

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

        public string wRollTranStatus {
            get { return _wRollTranStatus; }
            set {
                Set(() => wRollTranStatus, ref _wRollTranStatus, value);
            }
        }

        public decimal wRollingKey {
            get { return _wRollingKey; }
            set {
                Set(() => wRollingKey, ref _wRollingKey, value);
                RaisePropertyChanged("wWinLoss");
            }
        }

        public decimal? wTableCheckOutAmt {
            get { return _wTableCheckOutAmt; }
            set {
                if (value < 0 || value == null) {
                    value = 0;
                }
                Set(() => wTableCheckOutAmt, ref _wTableCheckOutAmt, value);
                RaisePropertyChanged("wWinLoss");
            }
        }




        private decimal _wCheckOutCashAmt = 0;
        public decimal wCheckOutCashAmt {
            get { return _wCheckOutCashAmt; }
            set { Set(() => wCheckOutCashAmt, ref _wCheckOutCashAmt, value); }
        }

        private decimal _wCheckOutChipAmt = 0;
        public decimal wCheckOutChipAmt {
            get { return _wCheckOutChipAmt; }
            set { Set(() => wCheckOutChipAmt, ref _wCheckOutChipAmt, value); }
        }



        public string wAgentCName {
            get { return __CName; }
            set { Set(() => wAgentCName, ref __CName, value); }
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

        public string wCurrCode {
            get { return __wCurrCode; }
            set {
                Set(() => wCurrCode, ref __wCurrCode, value);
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

                //----------------------------------------------------------------//
                string _Remark = string.Concat("[" + __wAgentCode_Display, " ", "離場存回 ", Lang.global_txtAmount10k, " ", Convert_10K(wTableCheckOutAmt), " ", SysInfo.CurrencyList.Where(q => q.wCurrCode == wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wCName).FirstOrDefault(), "]");

                pTM.wDepositor = __CName;
                pTM.wFuncCd = FunctionCd;
                pTM.TransferDtl = new List<TransferModelDtl>();
                pTM.wSearchOverSea = 'N';
                pTM.wRemark = _Remark;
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
                        wChip = wCheckOutChipAmt ,
                        wCashChip = wCheckOutCashAmt,
                        wSuspend = wSuspend,
                        wRemark=wRemark
                    }
                };

                char _TryRun = 'Y';

                if ((wCheckOutCashAmt + wCheckOutChipAmt) == 0) {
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


                    bool rtn = CreatePopup(typeof(RollsMary.Rolling.View.Popup.PopupRollingTransferCentreView), "COUNTERROLLINGCHECKOUT", pTCM);

                    pTCM.pTM.wAuthBy = __UpdateAuthRid;


                    if (rtn) {
                        rt.pTryRun = 'N';
                        SetRollingCentreChipIRp _rp_Confirm = await _repository.SetRollingCentreChipIAsync(rt);
                        if (_rp_Confirm.ErrCode == 0) {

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

        private string Convert_10K(decimal? pvalue) {
            return ((decimal)new Amount10kConvertor().Convert(pvalue ?? 0, null, null, null)).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }
        #endregion




    }

}