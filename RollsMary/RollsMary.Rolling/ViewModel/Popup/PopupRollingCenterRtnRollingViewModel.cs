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
    public class PopupRollingCenterRtnRollingViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupRollingCenterRtnRollingViewModel>(TypeKey);
        }

        private RollingRepository _repository = new RollingRepository();
        private long? __UpdateAuthRid;


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPROLLINGRTN;
            this.TitleName = Lang.txtReturnLastMonthRolling;

            base.Set_ViewModel();
        }

        public override void Preload() {

            __PageAgentCodeIn = (((RollingTranModel)ParamIn).wAgentCodeIn);

            wAgentCodeIn = (((RollingTranModel)ParamIn).wAgentCodeIn);
            wTranNo = (((RollingTranModel)ParamIn).wTranNo);
            wAgentCName = (((RollingTranModel)ParamIn).wCName);
            wCurrCode = (((RollingTranModel)ParamIn).wCurrCode);
            wAgentCName = (((RollingTranModel)ParamIn).wCName);
            wBatchGuid = (((RollingTranModel)ParamIn).wBatchGuid);
            wAgentCardCodeDisplay = (((RollingTranModel)ParamIn).wAgentCardCodeDisplay);
            wChipCode = (((RollingTranModel)ParamIn).wChipCode);
            base.Preload();
        }

        public override bool Before_SaveCommand() {


            if ((wCheckOutCashAmt + wCheckOutChipAmt) <= 0) {
                ShowMessage(DialogType.Warning, Lang.txtMsgLessThanZero);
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
        private string __GuidType = "CRL"; // CRL | BRL | TRL |TBR
        
        

        private string _wAgentCodeIn;   
        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
            }
        }

        private string _wTranNo;
        public string wTranNo {
            get { return _wTranNo; }
            set {
                Set(() => wTranNo, ref _wTranNo, value);
            }
        }

        private string _wChipCode;
        public string wChipCode {
            get { return _wChipCode; }
            set {
                Set(() => wChipCode, ref _wChipCode, value);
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
            set {

                decimal _rounding = SysInfo.ChipList.Where(s => s.wCompNo == LoginInfo.wCompNo && s.wChipCode == wChipCode).Select(x => x.wRollingRounding).FirstOrDefault();

                decimal _NewwSourceAmt = _rounding != 0 ? Math.Floor(value / _rounding) * _rounding : value;
                if (value != _NewwSourceAmt) {
                    _NewwSourceAmt = _NewwSourceAmt + _rounding;
                }

                Set(() => wCheckOutChipAmt, ref _wCheckOutChipAmt, _NewwSourceAmt);
            }
        }


        private string _wAgentCName;
        public string wAgentCName {
            get { return _wAgentCName; }
            set { Set(() => wAgentCName, ref _wAgentCName, value); }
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

        private string _wAgentCardCodeDisplay;
        public string wAgentCardCodeDisplay {
            get { return _wAgentCardCodeDisplay; }
            set {
                Set(() => wAgentCardCodeDisplay, ref _wAgentCardCodeDisplay, value);
            }
        }
        #endregion

        #region Function


        private async void SaveData(bool isPrint = false) {
            IsBusy = true;
            try {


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
                        wSuspend = 'N',
                        wRemark=wRemark
                    }
                };

                char _TryRun = 'Y';

                if ((wCheckOutCashAmt + wCheckOutChipAmt) == 0) {
                    ShowMessage(DialogType.Warning, Lang.global_msgInputAmountError);
                    return;

                }

                SetRollingCentreRtnLastMthRollingRt rt = new SetRollingCentreRtnLastMthRollingRt() {

                    pRollingXML = _RollingXML.ToArray(),
                    pTryRun = _TryRun

                };


                SetRollingCentreRtnLastMthRollingRp _rp = await _repository.SetRollingCentreRtnLastMthRollingAsync(rt);


                if (_rp.ErrCode == 0) {


                    Model.RollingConfirmModel _confirmmodel = new Model.RollingConfirmModel();
                    if (_rp.wLst != null)
                        _rp.wLst.ToList().ForEach(e => {
                            _confirmmodel.wCName = e.wCName;
                            _confirmmodel.wRollingCard = e.wCardCode;
                            _confirmmodel.wRolling = (e.wRolling ?? 0) * -1;
                            _confirmmodel.wIsKey = e.wKey == 'Y' ? true : false;
                        });


                    bool rtn = CreatePopup(typeof(RollsMary.Rolling.View.Popup.PopupRollingConfirmView), "COUNTERROLLINGRTN", _confirmmodel);


                    if (rtn) {
                        _RollingXML[0].wAuthBy = __UpdateAuthRid ?? 0;
                        rt.pRollingXML = _RollingXML.ToArray();
                        rt.pTryRun = 'N';
                        SetRollingCentreRtnLastMthRollingRp _rp_Confirm = await _repository.SetRollingCentreRtnLastMthRollingAsync(rt);
                        if (_rp_Confirm.ErrCode == 0) {

                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);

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
            //if (pRtnType == PopupResultType.Success)
            //    __UpdateAuthRid = ((TransferCentreModel)pRtn).pTM.wAuthBy;
            //base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private string Convert_10K(decimal? pvalue) {
            return ((decimal)new Amount10kConvertor().Convert(pvalue ?? 0, null, null, null)).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }
        #endregion




    }

}