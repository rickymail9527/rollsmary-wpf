using GalaSoft.MvvmLight.Command;
using RollsMary.BPlay.BPlayService;
using RollsMary.BPlay.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.BPlay.ViewModel.Popup {
    public class BPlayExchangeViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        private IBPlayRepository __repository;

        public BPlayExchangeViewModel(IBPlayRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.BPLAY_EXCHANGE;

            ModuleTitle = Lang.typeBPlay_Exchange_Core;
            TitleName = Lang.typeBPlay_Exchange_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            CanExchange = ((BPlayModel)ParamIn).pCanExchange;

            SetBPlayExchangeRp _u = __repository.SetBPlayExchange((SetBPlayExchangeRt)ParamIn.bRt);
            if (_u.ErrCode == 0 || _u.ErrCode == 2) {
                BPlayExchangeData = new ObservableCollection<SetBPlayExchangeResult>(_u.wLst);

                CanDel = !((BPlayModel)ParamIn).pCanExchange;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
            }

            base.Preload();
        }

        #region Command
        protected RelayCommand __DelCommand;
        public RelayCommand DelCommand {
            get {
                return __DelCommand ??
                       (__DelCommand =
                           new RelayCommand(Check_Del_Exchange)
                       );
            }
        }


        protected RelayCommand __SubmitCommand;
        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(Check_Exchange)
                       );
            }
        }

        protected RelayCommand __CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }

        #endregion

        #region Data Binding

        private bool __CanExchange = true;
        public bool CanExchange { get { return __CanExchange; } set { Set(() => CanExchange, ref __CanExchange, value); } }

        private bool __CanDel = false;
        public bool CanDel { get { return __CanDel; } set { Set(() => CanDel, ref __CanDel, value); } }

        private ObservableCollection<SetBPlayExchangeResult> __BPlayExchangeData;
        public ObservableCollection<SetBPlayExchangeResult> BPlayExchangeData { get { return __BPlayExchangeData; } set { Set(() => BPlayExchangeData, ref __BPlayExchangeData, value); } }

        private string __wRollBackRemark = "";
        public string wRollBackRemark { get { return __wRollBackRemark; } set { Set(() => wRollBackRemark, ref __wRollBackRemark, value); } }

        #endregion

        #region Function
        private void Check_Del_Exchange() {
            Check_ActionCodeProcess("DELETE", ParamIn, ViewModelCode.BPLAY_EXCHANGE);
        }

        private void Check_Exchange() {
            ((SetBPlayExchangeRt)ParamIn.bRt).pRunInsert = 'Y';
            Check_ActionCodeProcess("UPDATE", ParamIn, ViewModelCode.BPLAY_EXCHANGE);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            switch (pActionType) {
                case "UPDATE":

                    ((SetBPlayExchangeRt)pParam.bRt).pUpdBy = UpdateUserRid ?? 0;
                    ((SetBPlayExchangeRt)pParam.bRt).pAuthBy = UpdateAuthRid ?? 0;

                    SetBPlayExchangeRp _u = __repository.SetBPlayExchange((SetBPlayExchangeRt)pParam.bRt);
                    if (_u.ErrCode == 0) {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                        //IOU Print out
                        GetBPlayIOURowIDRp _iou = __repository.GetBPlayIOURowID(new GetBPlayIOURowIDRt() { pGuid = _u.wLst.FirstOrDefault().wGUID });
                        foreach (var item in _iou.wLst) {
                            BaseSinglePrint(item.RowID, "IOU");
                        }

                        //SMS
                        if (_u.wLst.Any()) {
                            SendBPlayExchangeSMS(_u.wLst.Select(s => s.wGUID).FirstOrDefault());
                        }
                        Run_CloseCommand(PopupResultType.Success);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                    }

                    break;
                case "DELETE":

                    Base.BaseService.SetTransferCentreRollBackRp _rp = Set_TransferCentreRollBack(new Base.BaseService.SetTransferCentreRollBackRt() {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                        bMainCounter = LoginInfo.wCounterMain,
                        pType = "BPLAY",
                        pRemark = wRollBackRemark,
                        pRollBackGUID = BPlayExchangeData.FirstOrDefault().wGUID,
                        pTryRun = 'N',
                        pIsTransfer = 'Y',
                        pUpdBy = UpdateUserRid ?? 0,
                        pAuthBy = UpdateAuthRid ?? 0,
                    });

                    if (_rp.ErrCode == 0) {
                        ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                        PopupClose(true);
                    } else {
                        ShowMessage(DialogType.Error, _rp.msg);
                    }

                    break;
            }
        }

        private void SendBPlayExchangeSMS(string wGuid) {
            string _SMSType = "";
            List<long> _TranRowIDLst = new List<long>();
            List<long> _IOURowIDLst = new List<long>();
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
            Share.Models.SMS.SetSMSModel _tmpSMSModel = new Share.Models.SMS.SetSMSModel();
            List<GetTransferAllTran_BPlayResult> transferAllTran_BPlayLst = new List<GetTransferAllTran_BPlayResult>();
            GetTransferAllTran_BPlayRt pRt = new GetTransferAllTran_BPlayRt() { pGuid = wGuid };
            GetTransferAllTran_BPlayRp _u = __repository.GetTransferAllTran_BPlay(pRt);
            decimal chipBAmt = decimal.Zero;
            List<string> smsNoticeAgentLst = new List<string>();
            if (_u.wLst.Any()) {
                transferAllTran_BPlayLst = _u.wLst.ToList();
                List<long> _excludeTranIDLst = new List<long>();
                foreach (GetTransferAllTran_BPlayResult _result in transferAllTran_BPlayLst) {
                    chipBAmt = decimal.Zero;
                    long _RowIDForSetSMS = (long)_result.RowID;
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    if (!_excludeTranIDLst.Contains(_RowIDForSetSMS)) {
                        //IOU
                        if (_result.wTransferType == TransferType.IOU.ToString()) {
                            if (_result.wTranType.EndsWith("R")) {
                                _SMSType = SMSTemplateType.SMS_IOURTN;
                                _IOURowIDLst.Add(_RowIDForSetSMS);
                            } else {
                                _SMSType = SMSTemplateType.SMS_IOU;
                            }
                        }//存卡, 存單
                        else if (_result.wTransferType == TransferType.CHIP.ToString()) {
                            _SMSType = SMSTemplateType.SMS_BPLAY_SETTLEPROCESS;
                            if (_result.wIsInternal == "N") {
                                foreach (GetTransferAllTran_BPlayResult _tmpResult in transferAllTran_BPlayLst) {
                                    if (_result.wAgentCodeIn == _tmpResult.wAgentCodeIn
                                        //BPlay 結算同agent 存取會以一條訊息出 所以Type B不用同TranType
                                        && ((_result.wTranType == _tmpResult.wTranType && _tmpResult.wType == "I") || _tmpResult.wType == "B")
                                        && _result.wCurrCode == _tmpResult.wCurrCode
                                        && _result.wTransferType == _tmpResult.wTransferType) {
                                        //if (_tmpResult.wIsInternal == "N") {
                                        _TranRowIDLst.Add((long)_tmpResult.RowID);
                                        _excludeTranIDLst.Add((long)_tmpResult.RowID);
                                        //}
                                        if (_tmpResult.wType == "B") {
                                            chipBAmt = chipBAmt + ((_tmpResult.wAmount ?? 0) * ((_tmpResult.wTranType == "CS") ? 1 : -1));
                                        }
                                        if (_tmpResult.wType == "B" && _tmpResult.wTranType == "CS" && !smsNoticeAgentLst.Contains(_tmpResult.wAgentCodeIn)) {
                                            smsNoticeAgentLst.Add(_tmpResult.wAgentCodeIn);
                                        }
                                    }
                                }
                                _smsModel.pRowIDList = _TranRowIDLst;
                                _TranRowIDLst = new List<long>();
                            }
                        } else if (_result.wTransferType == TransferType.CAPITAL.ToString() && _result.wType != "H")
                            _SMSType = SMSTemplateType.SMS_CAPITAL;
                        else if (_result.wTransferType == TransferType.SPIOU.ToString()) {
                            if (_result.wTranType != "TSR" && _result.wTranType != "TSO" && _result.wTranType != "CWR" && _result.wTranType != "CWO" && !_result.wTranType.Contains("O") && SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_SMS_SPECIALIOU") == "Y") {
                                if (_result.wType == "F") {
                                    _SMSType = SMSTemplateType.SMS_IOURTN_FOREIGN;
                                } else {
                                    _SMSType = SMSTemplateType.SMS_IOURTN_OPERATE;
                                }
                                _IOURowIDLst.Add(_RowIDForSetSMS);
                            }
                        } else if (_result.wTransferType == TransferType.CUSTCHIP.ToString()) {
                            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "") == "Y") {
                                _SMSType = SMSTemplateType.SMS_SCMV3_CUSTSTORE;//R#54739,OP#23490,電投存卡（代理戶口）（E城）
                            } else {
                                _SMSType = SMSTemplateType.SMS_CUSTSTORE;
                            }
                        }

                        _smsModel.RowID = _RowIDForSetSMS;
                        _smsModel.pGuid = wGuid;
                        _smsModel.SMSType = _SMSType;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.ActionType = 'I';
                        _smsModel.pUpdBy = UpdateUserRid;
                        if (_result.wTransferType == TransferType.IOU.ToString() && _result.wTranType.EndsWith("R")) {
                            _tmpSMSModel = _smsModel;
                        }
                        //else if (_result.wTransferType == TransferType.CHIP.ToString() && _result.wType == "B" && _result.wTranType == "CS") {
                        //    _tmpSMSModel = _smsModel;
                        //} 
                        else {
                            if (_result.wTransferType == TransferType.CHIP.ToString()) {
                                if (_result.wIsInternal == "N" && (_result.wType != "B" || (_result.wType == "B" /*&& chipBAmt != 0*/)))
                                    smsModelList.Add(_smsModel);
                            } else {
                                if (_result.wType != "H")
                                    smsModelList.Add(_smsModel);
                            }
                            if (_result.wType == "B" && _result.wTranType == "CS" && !smsNoticeAgentLst.Contains(_result.wAgentCodeIn)) {
                                smsNoticeAgentLst.Add(_result.wAgentCodeIn);
                            }
                        }
                        //    _smsList.AddRange(_sms.wData);
                    }
                }
                if (_IOURowIDLst.Count > 0) {
                    _tmpSMSModel.pRowIDList = _IOURowIDLst;
                    smsModelList.Add(_tmpSMSModel);
                }

                if (!string.IsNullOrEmpty(_SMSType)) {
                    BaseSetSMS(smsModelList);
                }

                CheckSMSNotice(smsNoticeAgentLst);
            }
        }

        #endregion

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();
        }


    }

}