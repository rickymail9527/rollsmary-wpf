
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.IO;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Documents;
using System.Xml.Serialization;

namespace RollsMary.Rolling.ViewModel.Popup {
    public class PopupRollingCentreFundProcessingDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        private IRollingRepository __repository;
        private RollingCentreChipIModel[] _pChipIXML;
        private GetRollingCentreInOutResult[] _pTipsXML;

        public PopupRollingCentreFundProcessingDtlViewModel(IRollingRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPROLLINGFUNDPROCESSING;

            ModuleTitle = Lang.typePOPROLLINGEXCHANGE_Core;
            TitleName = Lang.typePOPROLLINGEXCHANGE_Core;

            base.Set_ViewModel();
        }


        public override void Preload() {

            if (ParamIn.bType == "CHECKOUT") {
                SetProcessRollingCentreFundProcessingRt request = (SetProcessRollingCentreFundProcessingRt)ParamIn.bRt;
                SetProcessRollingCentreFundProcessingRp _u = __repository.SetProcessRollingCentreFundProcessing(request);

                if (_u.ErrCode == 0) {

                    CanDel = false;
                    CanExchange = true;

                    if (_u.wTransferCentreXML != null) {


                        List<SetTransferCentreResult> _rList = new List<SetTransferCentreResult>();
                        SetTransferCentreResult _r = new SetTransferCentreResult();

                        foreach (var item in _u.wTransferCentreXML.Descendants("Record")) {

                            _r = new SetTransferCentreResult();

                            foreach (var items in item.Attributes()) {

                                var property = TypeDescriptor.GetProperties(_r)[items.Name.LocalName.ToString()];
                                var convertedValue = property.Converter.ConvertFrom(items.Value);
                                property.SetValue(_r, convertedValue);

                            }
                            _rList.Add(_r);
                        }

                        KeyRollingTransferResult = new ObservableCollection<SetTransferCentreResult>(_rList);

                        wTranAgentCode_Display = KeyRollingTransferResult.FirstOrDefault().wTranAgentCode_Display;
                        wCName = KeyRollingTransferResult.FirstOrDefault().wCName;
                        ShowRollingList = Visibility.Visible;

                        //取得轉碼總數
                        var _rt = __repository.GetRollingSummaryByTranNo(new GetRollingSummaryByTranNoRt {
                            pTranNo = ((SetProcessRollingCentreFundProcessingRt)ParamIn.bRt).pRollingXML[0].wRollTranNo,
                            pBatchGuid = ((SetProcessRollingCentreFundProcessingRt)ParamIn.bRt).pRollingXML[0].wBatchGuid
                        });
                        if (_rt.msg == "OK") {
                            _GetRollingSummaryByTranNoResult = _rt.mRollingSummary;
                        } else {
                            ShowMessage(DialogType.Error, _rt.msg);
                        }
                    }

                    RollingCentreCheckOutData = new ObservableCollection<SetRollingCentreExchangeV2Result>(_u.wLst);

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

        private ObservableCollection<SetRollingCentreExchangeV2Result> __RollingCentreCheckOutData = new ObservableCollection<SetRollingCentreExchangeV2Result>();
        public ObservableCollection<SetRollingCentreExchangeV2Result> RollingCentreCheckOutData { get { return __RollingCentreCheckOutData; } set { Set(() => RollingCentreCheckOutData, ref __RollingCentreCheckOutData, value); } }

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
            int _base = 10000;

            if (KeyRollingTransferResult != null && _GetRollingSummaryByTranNoResult != null
                && ((KeyRollingTransferResult.Sum(s => s.wRolling) + _GetRollingSummaryByTranNoResult.wTranBal) < 0
                || (KeyRollingTransferResult.Sum(s => s.wRolling) + _GetRollingSummaryByTranNoResult.wCageDailyBal) < 0
                || (KeyRollingTransferResult.Sum(s => s.wRolling) + _GetRollingSummaryByTranNoResult.wCageMthBal) < 0)) {
                ShowDialogMessage(String.Format(Lang.global_msgNegativeAmtAfterRolling_DTL.Replace("\\r\\n", Environment.NewLine)
                    , ((decimal)(KeyRollingTransferResult.Sum(s => s.wRolling) / _base)).ToString(ConstantString.STR_AMT_FORMAT)
                    , (_GetRollingSummaryByTranNoResult.wTranBal / _base).ToString(ConstantString.STR_AMT_FORMAT)
                    , (_GetRollingSummaryByTranNoResult.wCageDailyBal / _base).ToString(ConstantString.STR_AMT_FORMAT)
                    , (_GetRollingSummaryByTranNoResult.wCageMthBal / _base).ToString(ConstantString.STR_AMT_FORMAT)
                    )

                    , DialogType.WarningConfirm);
                if (!__continueSave) {
                    __continueSave = true;
                    return;
                }
            }
            //((SetBPlayExchangeRt)ParamIn.bRt).pRunInsert = 'Y';
            Check_ActionCodeProcess("UPDATE", ParamIn, ViewModelCode.POPROLLINGEXCHANGEDTL);
        }

        private async void SendSMSRollingAsync(string pGUID) {
            GetRollTranDtl_ByGuidRp _rp = await __repository.GetRollTranDtl_ByGuidAsync(new GetRollTranDtl_ByGuidRt {
                pGuid = pGUID
            });

            if (_rp.msg == "OK") {
                if (_rp.wLst.Any()) {
                    decimal _cashRollAmt = KeyRollingTransferResult.Select(s => s.wRolling).FirstOrDefault() ?? 0;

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

        public static T ConvertXmlStringToObject<T>(string pXmlString, string pRootName = "DataSet", string pElementName = "Record") {
            T pClassObject;
            XmlRootAttribute xRoot = new XmlRootAttribute();
            xRoot.ElementName = pElementName;
            xRoot.IsNullable = true;
            XmlSerializer xmlSerializer = new XmlSerializer(typeof(T), xRoot);
            using (StringReader stringReader = new StringReader(pXmlString)) {
                pClassObject = (T)xmlSerializer.Deserialize(stringReader);
            }
            return pClassObject;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            switch (pActionType) {
                case "UPDATE":
                    SetProcessRollingCentreFundProcessingRt bRt = (SetProcessRollingCentreFundProcessingRt)pParam.bRt;
                    bRt.pRollingXML.FirstOrDefault().wUpdBy = UpdateUserRid ?? 0;
                    bRt.pRollingXML.FirstOrDefault().wAuthBy = UpdateAuthRid ?? 0;
                    bRt.pTryRun = 'N';
                    SetProcessRollingCentreFundProcessingRp _u = __repository.SetProcessRollingCentreFundProcessing(bRt);

                    try {
                        if (_u.wTransferCentreXML != null) {

                            List<SetTransferCentreResult> _rList = new List<SetTransferCentreResult>();
                            SetTransferCentreResult _r = new SetTransferCentreResult();

                            foreach (var item in _u.wTransferCentreXML.Descendants("Record")) {

                                _r = new SetTransferCentreResult();

                                foreach (var items in item.Attributes()) {

                                    var property = TypeDescriptor.GetProperties(_r)[items.Name.LocalName.ToString()];
                                    var convertedValue = property.Converter.ConvertFrom(items.Value);
                                    property.SetValue(_r, convertedValue);

                                }
                                _rList.Add(_r);
                            }

                            if (_rList.Count() > 0) {
                                UcCustomerViewModel bData = (UcCustomerViewModel)ParamIn.bData;
                                if (_rList.FirstOrDefault().wCustomerRID != null
                                    && bData.UcPhotoVM.wPhoto != null) {
                                    bData.UcPhotoVM.SaveFile(_rList.FirstOrDefault().wCustomerRID.ToString());
                                }
                            }
                        }
                    } catch (Exception xx) {
                    }


                    if (_u.ErrCode == 0) {
                        SendSMSCentre(_u.wGUID);
                        SendSMSRollingAsync(_u.wGUID);



                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                        if (ParamIn.bIsPrint) {
                            if (bRt.pRollingXML.FirstOrDefault().wChip > 0) {
                                SetSlip(ParamIn.bRefNo);
                            }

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

            GetRollTranDtlByTranNo_CheckOutRp _rp = await __repository.GetRollTranDtlByTranNo_CheckOut(new GetRollingTranDtlByTranNoRt() { pTranNo = pTranNo });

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
