using RollsMary.Base.Model;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Rolling.ViewModel {
    public class CounterRollOutSideViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CounterRollOutSideViewModel>(TypeKey);
        }

        private RollingRepository _repository = new RollingRepository();
        private long? __UpdateAuthRid;


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLLINGEDITREFNO;
            this.TitleName = Lang.txtOutSite;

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
            __wCurrCode = (((RollingTranModel)ParamIn).wCurrCode);
            __CName = (((RollingTranModel)ParamIn).wCName);
            base.Preload();
        }

        public override bool Before_SaveCommand() {


            if ((wTableCheckOutAmt == null || wTips == null) && __wshowType == "BG") {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {

            SaveData();
            base.Run_SaveCommand();

        }

        #region Data Binding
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

        public decimal? wTips {
            get { return _wTips; }
            set {
                if (value < 0 || value == null) {
                    value = 0;
                }
                Set(() => wTips, ref _wTips, value);
                RaisePropertyChanged("wWinLoss");
            }
        }

        public decimal? wWinLoss {
            get { return wTableCheckOutAmt - wRollingKey + wTips; }
            set { }
        }

        public string wAgentCName {
            get { return __CName; }
            set { Set(() => wAgentCName, ref __CName, value); }
        }
        #endregion

        #region Function


        private async void SaveData() {
            IsBusy = true;
            try {

                //CounterRollOutSideRt rt = new CounterRollOutSideRt() {
                //    pCompNo = Share.Global.LoginInfo.wCompNo,
                //    pTranNo = wTranNo,
                //    pAgentCodeIn = wAgentCodeIn,
                //    pLocation = Share.Global.LoginInfo.wLocation,
                //    pOutDateTime = DateTime.UtcNow.AddHours(8),
                //    pUpdBy = base.UpdateUserRid ?? 0,
                //    pAgentAcTypeUDSubmitJobModel = new Share.Models.AgentAcTypeUDSubmitJobModel {
                //        wAgentCodeIn = wAgentCodeIn,
                //        wCompNo = Share.Global.LoginInfo.wCompNo,
                //        wRollTranNo = wTranNo,
                //        wUpdBy = base.UpdateUserRid ?? 0,
                //        wTableCheckOutAmt = wTableCheckOutAmt,
                //        wTips = wTips,
                //        wWinLoss = wWinLoss

                //    }
                //};
                //string _rtn = await _repository.CounterRollOutSide(rt);

                long _offlineTranRID = 0; // RollsMary 3.5 Offline
                int _offlineTranMaxSeq = 0; // RollsMary 3.5 Offline				

                List<Share.Models.CounterRollingCheckOutModel> _RollingXML = new List<Share.Models.CounterRollingCheckOutModel>() {
                    new Share.Models.CounterRollingCheckOutModel() {
                        wCompNo = LoginInfo.wCompNo,
                        wRollTranNo = wTranNo,
                        wAgentCodeIn = wAgentCodeIn,
                        wOutDateTime = DateTime.UtcNow.AddHours(8),
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wTableCheckOutAmt = wTableCheckOutAmt??0,
                        wTips = wTips??0,
                        wWinLoss = wWinLoss??0
                    }
                };

                #region 綜合

                bool _IsTransfer = (__wshowType == "BG" && wTableCheckOutAmt > 0);

                TransferCentreModel pTCM = new TransferCentreModel();

                if (_IsTransfer) {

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
                    string _Remark = string.Concat("[" + __wAgentCode_Display, " ", "離場存回 ", Lang.global_txtAmount10k, " ", Convert_10K(wTableCheckOutAmt), " ", SysInfo.CurrencyList.Where(q => q.wCurrCode == __wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wCName).FirstOrDefault(), "]");

                    pTM.wDepositor = __CName;
                    pTM.wFuncCd = FunctionCd;
                    pTM.TransferDtl = new List<TransferModelDtl>();
                    pTM.wSearchOverSea = 'N';
                    pTM.wRemark = _Remark;
                    pTM.wSMSRemark = "";
                    pTM.wRateBase = 'D';
                    pTM.wCanVoid = 'Y';



                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = 1,
                        DtlID = 1,
                        wTranSeq = 1,
                        wTransferTranType = TransferTranType.FROM,
                        wTransferType = TransferType.CASH,
                        RowID = 0,
                        wAgentCodeIn = wAgentCodeIn,
                        wType = "",
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wAmount = wTableCheckOutAmt ?? 0,
                        wCurrCode = __wCurrCode,
                        wFxRate = 1,
                        wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == __wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 0,
                        wRefNo = "",
                        wRemark = _Remark,
                        wSysRemark = _Remark,
                        wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                    });

                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = 1,
                        DtlID = 2,
                        wTranSeq = 2,
                        wTransferTranType = TransferTranType.TO,
                        wTransferType = TransferType.CAPITAL,
                        RowID = 0,
                        wAgentCodeIn = wAgentCodeIn,
                        wType = "G",
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wAmount = wTableCheckOutAmt ?? 0,
                        wCurrCode = __wCurrCode,
                        wFxRate = 1,
                        wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == __wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 0,
                        wRefNo = "",
                        wRemark = _Remark,
                        wSysRemark = _Remark,
                        CapitalDtl = new CapitalTranDtl() { DtlID = 2 },
                        wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                    });



                    pTCM.pTM = pTM;
                }

                #endregion

                SetCounterRollingCheckOutRt rt = new SetCounterRollingCheckOutRt() {
                    pRollingXML = _RollingXML.ToArray(),
                    pTransferXML = _IsTransfer ? pTCM.pTM : null,
                    pGUID = GenGuid("CRC"),
                    pTryRun = 'Y',
                    pIsTransfer = _IsTransfer ? 'Y' : 'N',
                    bIsOffline = LoginInfo.wIsOffline,
                    bMainCompNo = LoginInfo.wCompMainNo
                };


                SetCounterRollingCheckOutRp _rp = await _repository.SetCounterRollingCheckOutAsync(rt);


                if (_rp.ErrCode == 0) {

                    if (_IsTransfer) {

                        pTCM.TransferCentreResult = new System.Collections.ObjectModel.ObservableCollection<Base.BaseService.SetTransferCentreResult>();

                        if (_rp.wLst != null)
                            _rp.wLst.ToList().ForEach(e => pTCM.TransferCentreResult.Add(e.CastWithPropertyNames<Base.BaseService.SetTransferCentreResult>()));


                        bool rtn = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupTransferCentreView), "COUNTERROLLINGCHECKOUT", pTCM);

                        pTCM.pTM.wAuthBy = __UpdateAuthRid;

                        if (rtn) {
                            rt.pTryRun = 'N';
                            SetCounterRollingCheckOutRp _rp_Confirm = await _repository.SetCounterRollingCheckOutAsync(rt);
                            if (_rp_Confirm.ErrCode == 0) {
                                BaseSetOfflineInfo(OFFLINE_TRAN_MAIN_TYPE.ROLLTRAN, OFFLINE_TRAN_METHOD.SETCOUNTERROLLINGCHECKOUT, rt.pGUID, rt, 'N', ref _offlineTranRID, ref _offlineTranMaxSeq);

                                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                                PopupClose(true);
                            } else {
                                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp_Confirm.msg);
                            }

                        } else {
                            ShowMessage(DialogType.Information, Lang.global_btnCancel);
                        }

                    } else {
                        BaseSetOfflineInfo(OFFLINE_TRAN_MAIN_TYPE.ROLLTRAN, OFFLINE_TRAN_METHOD.SETCOUNTERROLLINGCHECKOUT, rt.pGUID, rt, 'N', ref _offlineTranRID, ref _offlineTranMaxSeq);

                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        PopupClose(true);
                    }

                    BaseSetOfflineTranCompleted((long)_offlineTranRID);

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