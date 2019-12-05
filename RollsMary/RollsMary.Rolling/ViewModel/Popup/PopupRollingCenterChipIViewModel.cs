using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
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
using System.Windows;
using System.Windows.Controls;
using System.Windows.Documents;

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

            LoadAgentProfileConditionSet(wAgentCodeIn);
            base.Preload();
        }

        public override bool Before_SaveCommand() {


            if ((wCheckOutCashAmt == null || wCheckOutChipAmt == null)) {
                ShowMessage(DialogType.Warning, Lang.txtMsgLessThanZero);
                return false;
            }

            if ((wCheckOutCashAmt < 0 || wCheckOutChipAmt < 0)) {
                ShowMessage(DialogType.Warning, Lang.txtMsgLessThanZero);
                return false;
            }

            if ((wCheckOutCashAmt + wCheckOutChipAmt) <= 0 && wSuspend == 'N') {
                ShowMessage(DialogType.Warning, Lang.txtMsgLessThanZero);
                return false;
            }

            if (UcCustomerVM == null || string.IsNullOrEmpty(UcCustomerVM.wCustCName)) {
                ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCustCName));
                return false;
            }
            // OP#30229 20190626 離場存單/取現 電話通知 符合條件時  保存彈出提示框
            if (IsChipIOrCashNotify) {
                if (MessageBox.Show(Lang.msgAskConfirmTelInformUpLvl, "", MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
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

        private UcCustomerViewModel __ucCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (__ucCustomerVM == null) {
                    __ucCustomerVM = new UcCustomerViewModel() { ShowUpload = true, IsPopImage = false, IsDisplayImageRight = true };
                    __ucCustomerVM.PropertyChanged += __ucCustomerVM_PropertyChanged;
                }
                return __ucCustomerVM;
            }
        }

        private void __ucCustomerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wRefRID":
                    wIDNo = UcCustomerVM.wIDNo;
                    break;

                case "CustomerData":

                    break;
            }
        }

        private string __wIDNo;
        public string wIDNo { get { return __wIDNo; } set { Set(() => wIDNo, ref __wIDNo, value); } }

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

        private string __ChipStoreType = "STORE_M";
        public string ChipStoreType {
            get { return __ChipStoreType; }
            set {
                Set(() => ChipStoreType, ref __ChipStoreType, value);
            }
        }

        private bool __IsChipIOrCashNotify = false;
        public bool IsChipIOrCashNotify {
            get { return __IsChipIOrCashNotify; }
            set {
                Set(() => IsChipIOrCashNotify, ref __IsChipIOrCashNotify, value);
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
                        wDepositor = UcCustomerVM.wCustCName,
                        wIDNo = wIDNo,
                        wStoreType = ChipStoreType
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

                    foreach (var item in _RollingXML) {
                        item.wAuthBy = __UpdateAuthRid ?? 0;
                    }
                    rt.pRollingXML = _RollingXML.ToArray();

                    if (rtn) {
                        rt.pTryRun = 'N';
                        SetRollingCentreChipIRp _rp_Confirm = await _repository.SetRollingCentreChipIAsync(rt);
                        if (_rp_Confirm.ErrCode == 0) {
                            SendSMSCentre(_rp_Confirm.wGUID);

                            if (_rp_Confirm.wLst.Count() > 0) {
                                if (_rp_Confirm.wLst.FirstOrDefault().wCustomerRID != null
                                    && (UcCustomerVM.UcPhotoVM.wPhoto != null)) {
                                    UcCustomerVM.UcPhotoVM.SaveFile(_rp_Confirm.wLst.FirstOrDefault().wCustomerRID.ToString());
                                }
                            }

                            decimal _RollingAmt = pTCM.TransferCentreResult.Sum(s => s.wRolling) ?? 0;
                            if (_RollingAmt < 0) {

                                if (isPrint) {
                                    SetSlip(wTranNo);
                                }

                                SendSMSRollingAsync(_rp_Confirm.wGUID, _RollingAmt);

                            }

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

        private async void SendSMSRollingAsync(string pGUID, decimal pRolling) {
            GetRollTranDtl_ByGuidRp _rp = await _repository.GetRollTranDtl_ByGuidAsync(new GetRollTranDtl_ByGuidRt {
                pGuid = pGUID
            });

            if (_rp.msg == "OK") {
                if (_rp.wLst.Any()) {
                    decimal _cashRollAmt = pRolling;

                    List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                    if (_cashRollAmt != 0) {
                        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel {
                            wAgentCodeIn = _rp.wLst.Select(s => s.wAgentCodeIn).FirstOrDefault(),
                            SMSType = SMSTemplateType.SMS_ROLLING_CASH,
                            MainCompNo = LoginInfo.wCompMainNo,
                            ActionType = 'I',
                            RowID = _rp.wLst.Select(s => s.RowID).FirstOrDefault(),
                            pRollingCentreCashAmt = _cashRollAmt,
                            pUpdBy = (base.UpdateUserRid ?? AssignUpdateUserRid) ?? 0
                        };
                        smsModelList.Add(_smsModel);

                        BaseSetSMS(smsModelList);
                    }
                }
            }
        }


        private RichTextBox _rtbPrintContent;
        public RichTextBox rtbPrintContent {
            get { return _rtbPrintContent; }
            set {
                Set(() => rtbPrintContent, ref _rtbPrintContent, value);
            }
        }

        private string _rtbPrintContenttxt;
        public string rtbPrintContenttxt {
            get { return _rtbPrintContenttxt; }
            set {
                Set(() => rtbPrintContenttxt, ref _rtbPrintContenttxt, value);
            }
        }

        private async void SetSlip(string pTranNo) {

            GetRollTranDtlByTranNo_CheckOutRp _rp = await _repository.GetRollTranDtlByTranNo_CheckOut(new GetRollingTranDtlByTranNoRt() { pTranNo = pTranNo });

            if (_rp.wLst.Count() > 0) {

                GetRollTranDtlByTranNo_CheckOutResult RollTranDtl = _rp.wLst.FirstOrDefault();


                DateTimeToLocalConverter _localDatetimeConverter = new DateTimeToLocalConverter();

                rtbPrintContent = new RichTextBox();
                string richTextData = LoginInfo.wLineGrpCompCName + "\r\n";
                string _currChipStr = " " + RollTranDtl.wChipCode + "/" + RollTranDtl.wCurrCode;
                richTextData += Lang.wAgent + ": " + RollTranDtl.wAgentCode + RollTranDtl.wCardCode + "\r\n";
                richTextData += Lang.wRollDateTime + ": " + ((DateTime)_localDatetimeConverter.Convert(RollTranDtl.wRollDateTime, null, null, null)).ToString(ConstantString.STR_DATETIME) + "\r\n";
                if (RollTranDtl.wSetType == "KEY") {
                    string _printAmt = "";
                    if (RollTranDtl.wCapitalAmt != 0) _printAmt += string.Format("{0} ({1}) ", Func.GetValueByBase(RollTranDtl.wCapitalAmt).ToString(ConstantString.STR_AMT_FORMAT), "M");
                    if (RollTranDtl.wCashAmt != 0) _printAmt += string.Format("{0} ({1}) ", Func.GetValueByBase(RollTranDtl.wCashAmt).ToString(ConstantString.STR_AMT_FORMAT), "C");    // Lang.cashShort
                    if (RollTranDtl.wIOUAmt != 0) _printAmt += string.Format("{0} ({1})  ", Func.GetValueByBase(RollTranDtl.wIOUAmt).ToString(ConstantString.STR_AMT_FORMAT), "M");   // IOU
                    if (RollTranDtl.wCIOUAmt != 0) _printAmt += string.Format("{0} ({1})  ", Func.GetValueByBase(RollTranDtl.wCIOUAmt).ToString(ConstantString.STR_AMT_FORMAT), "M");    // Lang.ciouShort
                    if (RollTranDtl.wMIOUAmt != 0) _printAmt += string.Format("{0} ({1})  ", Func.GetValueByBase(RollTranDtl.wMIOUAmt).ToString(ConstantString.STR_AMT_FORMAT), "M");
                    //PRINT MORE DETAIL HERE
                    richTextData += Lang.wRolling_10K + ": " + _printAmt + _currChipStr + "\r\n";
                } else {
                    richTextData += Lang.wRolling_10K + ": " + Func.GetValueByBase(RollTranDtl.wRolling).ToString(ConstantString.STR_AMT_FORMAT) + _currChipStr + "\r\n";
                }
                richTextData += Lang.wGame10K + ": " + Func.GetValueByBase(RollTranDtl.wRollTranRolling).ToString(ConstantString.STR_AMT_FORMAT) + _currChipStr + "\r\n";
                FlowDocument myFlowDoc = new FlowDocument();

                rtbPrintContenttxt = richTextData;

                BasePrintSlip(rtbPrintContenttxt, LoginInfo.wPrinterRolling);
            }
        }

        private async void LoadAgentProfileConditionSet(string agentCodeIn) {
            IsChipIOrCashNotify = false;
            if (string.IsNullOrWhiteSpace(agentCodeIn)) {
                return;
            }

            var _rp = await _repository.GetAgentProfileConditionSetByAgentCodeIn(new GetAgentProfileConditionSetByAgentCodeInRt { pAgentCodeIn = agentCodeIn });
            if (_rp.msg == "OK") {
                if (_rp.wLst.Count() > 0) {
                    IsChipIOrCashNotify = _rp.wLst[0].IsChipIOrCashNotify == "Y" ? true : false;
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

        }

        #endregion




    }

}
