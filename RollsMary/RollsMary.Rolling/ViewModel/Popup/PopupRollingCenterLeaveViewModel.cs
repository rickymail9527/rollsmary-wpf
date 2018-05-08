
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

namespace RollsMary.Rolling.ViewModel.Popup {
    public class PopupRollingCenterLeaveViewModel : RollsMary.Base.ViewModel.ViewModelBase {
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
            FunctionCd = ViewModelCode.POPROLLINGOUTSIDE;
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

            //GetAgentIOUList(wAgentCodeIn, ((RollingTranModel)ParamIn).wRareType, __wCurrCode, ((RollingTranModel)ParamIn).wUsedIOU);

            GetAgentIOUList("1000010180", 'D', "HKD", ((RollingTranModel)ParamIn).wUsedIOU);
            base.Preload();
        }

        public override bool Before_SaveCommand() {


            if ((wTableCheckOutAmt == null || wTips == null) && __wshowType == "BG") {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }


            if ((wCheckOutCashAmt + wCheckOutChipAmt) != wTableCheckOutAmt) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoNotEqualCheckOut);
                return false;
            }

            if ((wChipCardAmt + wChipIAmt + wDrawCashAmt + wReturnMAmt) != wTableCheckOutAmt) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoNotEqualRollSource);
                return false;
            }

            decimal SumIOU_used = 0;
            decimal SumIOU_other = 0;
            SumIOU_used = IOULst_Using.Where(x => x.wIsSelected == true).Sum(x => x.wAmount);
            SumIOU_other = OtherIOULst.Where(x => x.wIsSelected == true).Sum(x => x.wAmount);

            if ((SumIOU_used + SumIOU_other) != wReturnMAmt) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoNotEqualReturnM);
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

        private decimal _wChipCardAmt = 0;
        public decimal wChipCardAmt {
            get { return _wChipCardAmt; }
            set { Set(() => wChipCardAmt, ref _wChipCardAmt, value); }
        }

        private decimal _wChipIAmt = 0;
        public decimal wChipIAmt {
            get { return _wChipIAmt; }
            set { Set(() => wChipIAmt, ref _wChipIAmt, value); }
        }

        private decimal _wReturnMAmt = 0;
        public decimal wReturnMAmt {
            get { return _wReturnMAmt; }
            set { Set(() => wReturnMAmt, ref _wReturnMAmt, value); }
        }

        private decimal _wDrawCashAmt = 0;
        public decimal wDrawCashAmt {
            get { return _wDrawCashAmt; }
            set { Set(() => wDrawCashAmt, ref _wDrawCashAmt, value); }
        }


        public string wAgentCName {
            get { return __CName; }
            set { Set(() => wAgentCName, ref __CName, value); }
        }

        private List<GetRollingCentreAgentIOUResult> _IOULst_Using;
        public List<GetRollingCentreAgentIOUResult> IOULst_Using {
            get { return _IOULst_Using; }
            set { Set(() => IOULst_Using, ref _IOULst_Using, value); }
        }

        private List<GetRollingCentreAgentIOUResult> _OtherIOULst;
        public List<GetRollingCentreAgentIOUResult> OtherIOULst {
            get { return _OtherIOULst; }
            set { Set(() => OtherIOULst, ref _OtherIOULst, value); }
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
                        wSysRemark = _Remark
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
                        CapitalDtl = new CapitalTranDtl() { DtlID = 2 }
                    });



                    pTCM.pTM = pTM;
                }

                #endregion

                SetCounterRollingCheckOutRt rt = new SetCounterRollingCheckOutRt() {
                    pRollingXML = _RollingXML.ToArray(),
                    pTransferXML = _IsTransfer ? pTCM.pTM : null,
                    pGUID = GenGuid("CRC"),
                    pTryRun = 'Y',
                    pIsTransfer = _IsTransfer ? 'Y' : 'N'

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
                                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                                PopupClose(true);
                            } else {
                                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp_Confirm.msg);
                            }

                        } else {
                            ShowMessage(DialogType.Information, Lang.global_btnCancel);
                        }

                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        PopupClose(true);
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                }

            } finally {
                IsBusy = false;

            }
        }


        private async void GetAgentIOUList(string pAgentCodeIn, char? pRateType, string pCurrCode, string[] UsingIOURefNo) {

            try {

                GetRollingCentreAgentIOURt _rt = new GetRollingCentreAgentIOURt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pRateType = pRateType.Value,
                    pCurrCode = pCurrCode

                };

                GetRollingCentreAgentIOURp _a = await _repository.GetRollingCentreAgentIOUAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {

                    IOULst_Using = _a.wLst.Where(o => UsingIOURefNo.Contains(o.wRefNo)).ToList();
                    OtherIOULst = _a.wLst.Except(IOULst_Using).ToList();

                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + ex.Message);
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