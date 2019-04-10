
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Xml.Linq;

namespace RollsMary.Rolling.ViewModel.Popup {
    public class PopupRollingCentreExchangeDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        private IRollingRepository __repository;

        public PopupRollingCentreExchangeDtlViewModel(IRollingRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPROLLINGEXCHANGE;

            ModuleTitle = Lang.typePOPROLLINGEXCHANGE_Core;
            TitleName = Lang.typePOPROLLINGEXCHANGE_Core;

            base.Set_ViewModel();
        }


        public override void Preload() {

            if (ParamIn.bType == "CHECKOUT") {
                SetRollingCentreExchangeRp _u = __repository.SetRollingCentreExchange((SetRollingCentreExchangeRt)ParamIn.bRt);

                if (_u.ErrCode == 0) {

                    CanDel = false;
                    CanExchange = true;

                    if (_u.wLst.Any(q => q.wTranType == "RR")) {

                        string xmlstr = _u.wLst.Where(q => q.wTranType == "RR").Select(s => s.wRemark).FirstOrDefault();

                        if (!string.IsNullOrEmpty(xmlstr)) {

                            var xml = XDocument.Parse(xmlstr);
                            SetTransferCentreResult _r = new SetTransferCentreResult();


                            foreach (var item in xml.Descendants("Record").FirstOrDefault().Attributes()) {

                                var property = TypeDescriptor.GetProperties(_r)[item.Name.LocalName.ToString()];
                                var convertedValue = property.Converter.ConvertFrom(item.Value);
                                property.SetValue(_r, convertedValue);

                            }

                            KeyRollingTransferResult = new ObservableCollection<SetTransferCentreResult>() { _r };
                            wTranAgentCode_Display = KeyRollingTransferResult.FirstOrDefault().wTranAgentCode_Display;
                            wCName = KeyRollingTransferResult.FirstOrDefault().wCName;
                            ShowRollingList = Visibility.Visible;

                            //取得轉碼總數
                            var _rt = __repository.GetRollingSummaryByTranNo(new GetRollingSummaryByTranNoRt {
                                pTranNo = ((SetRollingCentreExchangeRt)ParamIn.bRt).pRollingXML[0].wRollTranNo,
                                pBatchGuid = ((SetRollingCentreExchangeRt)ParamIn.bRt).pRollingXML[0].wBatchGuid
                            });
                            if (_rt.msg == "OK") {
                                _GetRollingSummaryByTranNoResult = _rt.mRollingSummary;
                            } else {
                                ShowMessage(DialogType.Error, _rt.msg);
                            }
                        }
                    }

                    RollingCentreCheckOutData = new ObservableCollection<SetRollingCentreExchangeResult>(_u.wLst.Where(q => q.wTranType != "RR"));

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                }
            } else {
                GetRollingCentreExchangeLogRp _u = __repository.GetRollingCentreExchangeLog(new GetRollingCentreExchangeLogRt() { pGuid = ParamIn.bGuid });

                if (_u.msg == "OK") {
                    CanDel = true;
                    CanExchange = false;
                    RollingCentreExchangeLogData = new ObservableCollection<GetRollingCentreExchangeLogResult>(_u.wLst);

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                }
            }

            RaisePropertyChanged("VisCheckOut");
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

        private bool __continueSave = true;
        private Visibility __showRollingList = Visibility.Collapsed;
        public Visibility ShowRollingList { get { return __showRollingList; } set { Set(() => ShowRollingList, ref __showRollingList, value); } }

        private string __wTranAgentCode_Display;
        public string wTranAgentCode_Display { get { return __wTranAgentCode_Display; } set { Set(() => wTranAgentCode_Display, ref __wTranAgentCode_Display, value); } }

        private string __wCName;
        public string wCName { get { return __wCName; } set { Set(() => wCName, ref __wCName, value); } }

        private bool __VisCheckOut = true;
        public bool VisCheckOut { get { return ParamIn == null ? false : ParamIn.bType == "CHECKOUT"; } }


        private bool __CanExchange = true;
        public bool CanExchange { get { return __CanExchange; } set { Set(() => CanExchange, ref __CanExchange, value); } }

        private bool __CanDel = false;
        public bool CanDel { get { return __CanDel; } set { Set(() => CanDel, ref __CanDel, value); } }


        private GetRollingSummaryByTranNoResult _GetRollingSummaryByTranNoResult;

        private ObservableCollection<SetRollingCentreExchangeResult> __RollingCentreCheckOutData = new ObservableCollection<SetRollingCentreExchangeResult>();
        public ObservableCollection<SetRollingCentreExchangeResult> RollingCentreCheckOutData { get { return __RollingCentreCheckOutData; } set { Set(() => RollingCentreCheckOutData, ref __RollingCentreCheckOutData, value); } }

        private ObservableCollection<GetRollingCentreExchangeLogResult> __RollingCentreExchangeLogData = new ObservableCollection<GetRollingCentreExchangeLogResult>();
        public ObservableCollection<GetRollingCentreExchangeLogResult> RollingCentreExchangeLogData { get { return __RollingCentreExchangeLogData; } set { Set(() => RollingCentreExchangeLogData, ref __RollingCentreExchangeLogData, value); } }

        private ObservableCollection<SetTransferCentreResult> _KeyRollingTransferResult;
        public ObservableCollection<SetTransferCentreResult> KeyRollingTransferResult {
            get { return _KeyRollingTransferResult == null ? _KeyRollingTransferResult : new ObservableCollection<SetTransferCentreResult>(_KeyRollingTransferResult.Where(q => q.wTransferTranType != "CHECK").ToList()); }
            set { Set(() => KeyRollingTransferResult, ref _KeyRollingTransferResult, value); }
        }


        private string __wRollBackRemark = "";
        public string wRollBackRemark { get { return __wRollBackRemark; } set { Set(() => wRollBackRemark, ref __wRollBackRemark, value); } }

        #endregion

        #region Function
        private void Check_Del_Exchange() {
            Check_ActionCodeProcess("DELETE", ParamIn, ViewModelCode.POPROLLINGEXCHANGE);
        }

        private void Check_Exchange() {
            //2019-03-30 一條龍 ,如果 離台泥碼(退碼數) > 轉碼數, 出一個負數提示
            if (KeyRollingTransferResult != null && _GetRollingSummaryByTranNoResult != null
                && ((KeyRollingTransferResult.Sum(s => s.wRolling) + _GetRollingSummaryByTranNoResult.wCageDailyBal) < 0 || (KeyRollingTransferResult.Sum(s => s.wRolling) + _GetRollingSummaryByTranNoResult.wCageMthBal) < 0)) {
                ShowDialogMessage(Lang.global_msgNegativeAmtAfterRolling, DialogType.WarningConfirm);
                if (!__continueSave) {
                    __continueSave = true;
                    return;
                }
            }
            //((SetBPlayExchangeRt)ParamIn.bRt).pRunInsert = 'Y';
            Check_ActionCodeProcess("UPDATE", ParamIn, ViewModelCode.POPROLLINGEXCHANGEDTL);
        }

        private async Task<decimal> GetRtnCashRollAmt() {
            decimal _cashRollAmt = 0;

            GetRollingCentreInfoRt _rt = new GetRollingCentreInfoRt() {
                pBatchGuid = ((SetRollingCentreExchangeRt)ParamIn.bRt).pRollingXML[0].wBatchGuid
            };
            GetRollingCentreRatioRp _rp = await __repository.GetRollingCentreRatioAsync(_rt);

            if (_rp.msg == "OK" && _rp.wLst.Any()) {
                decimal _KeySum = _rp.wLst.Sum(s => s.wRollKeyReal);
                decimal _CashAmt = _rp.wLst.Where(s => s.wRollTypeCode == "C").Select(s => s.wRollKeyReal).FirstOrDefault();

                if (_CashAmt != 0) {
                    _cashRollAmt = ((SetRollingCentreExchangeRt)ParamIn.bRt).pRollingXML[0].wChip * _CashAmt / _KeySum;
                }
            }

            return _cashRollAmt * -1;
        }

        private async void SendSMSRollingAsync(string pGUID) {
            GetRollTranDtl_ByGuidRp _rp = await __repository.GetRollTranDtl_ByGuidAsync(new GetRollTranDtl_ByGuidRt {
                pGuid = pGUID
            });

            if (_rp.msg == "OK") {
                if (_rp.wLst.Any()) {
                    decimal _cashRollAmt = await GetRtnCashRollAmt();

                    List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                    if (_cashRollAmt != 0) {
                        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel {
                            wAgentCodeIn = ((SetRollingCentreExchangeRt)ParamIn.bRt).pRollingXML[0].wAgentCodeIn,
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

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            switch (pActionType) {
                case "UPDATE":

                    ((SetRollingCentreExchangeRt)pParam.bRt).pRollingXML.FirstOrDefault().wUpdBy = UpdateUserRid ?? 0;
                    ((SetRollingCentreExchangeRt)pParam.bRt).pRollingXML.FirstOrDefault().wAuthBy = UpdateAuthRid ?? 0;
                    ((SetRollingCentreExchangeRt)pParam.bRt).pTryRun = 'N';

                    SetRollingCentreExchangeRp _u = __repository.SetRollingCentreExchange((SetRollingCentreExchangeRt)pParam.bRt);
                    if (_u.ErrCode == 0) {
                        SendSMSCentre(_u.wGUID);
                        SendSMSRollingAsync(_u.wGUID);

              

                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                        if (ParamIn.bIsPrint) {
                            BasePrint(_u.wGUID);
                        } else {
                            Run_CloseCommand(PopupResultType.Success);
                        }


                        
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                    }

                    break;
                case "DELETE":

                    Base.BaseService.SetTransferCentreRollBackRp _rp = Set_TransferCentreRollBack(new Base.BaseService.SetTransferCentreRollBackRt() {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                        bMainCounter = LoginInfo.wCounterMain,
                        pType = "ROLLING_EXCHANGE",
                        pRemark = wRollBackRemark,
                        pRollBackGUID = ParamIn.bGuid,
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

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {

            if (pFunctionCd == "Pop_Dialog_Message") {
                if (pRtnType == PopupResultType.Success) {
                    __continueSave = true;
                } else {
                    __continueSave = false;
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
        #endregion

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();
        }


    }

}
