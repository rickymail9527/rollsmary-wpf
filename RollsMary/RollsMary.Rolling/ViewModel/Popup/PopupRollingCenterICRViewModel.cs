using GalaSoft.MvvmLight.Command;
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
using System.Windows.Input;

namespace RollsMary.Rolling.ViewModel.Popup {
    public class PopupRollingCenterICRViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupRollingCenterICRViewModel>(TypeKey);
        }

        private RollingRepository _repository = new RollingRepository();
        private long? __UpdateAuthRid;


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPROLLINGICR;
            this.TitleName = Lang.type_ICR;

            //TitleName = Lang.txtContactRecord;
            base.Set_ViewModel();
        }

        public override void Preload() {


            if (ParamIn is RollingTranModel) {

                LoadICR(((RollingTranModel)ParamIn).wBatchGuid, ((RollingTranModel)ParamIn).bRefNo, "ROLLING");
                LoadRollingCard(((RollingTranModel)ParamIn).wBatchGuid);
                wCardCode = ((RollingTranModel)ParamIn).wCardCode;
            } else {

                //LoadICR(((RollingTranModel)ParamIn).wBatchGuid, ((RollingTranModel)ParamIn).bRefNo, "ICR");
                GetRollingCenterSourceHistoryICR_RollingCardResult _rst = (GetRollingCenterSourceHistoryICR_RollingCardResult)((ModelBase)ParamIn).bData;
                wRefNo = _rst.wICRRefNo;
                wAgentCName = _rst.wAgentCode_Display;
                wAmount = _rst.wICRAmount;
                wBalance = _rst.wICRAmount;
                wCardCode = _rst.wCardCode;
                wCurrCode = _rst.wCurrCode;
                wRolling = 0;
                LoadRollingCard(_rst.wBatchGuid);

                ICRRst = _rst;

            }



            base.Preload();
        }

        public override bool Before_SaveCommand() {

            if (GetRollingCenterSourceHistory_RollingCardLst.Where(x => string.IsNullOrEmpty(x.wCardCode)).Any()) {
                ShowMessage(DialogType.Warning, Lang.msgFillCardNo);
                return false;
            }


            if (GetRollingCenterSourceHistory_RollingCardLst.Select(x => x.wICRAmount).Sum() <= 0) {
                ShowMessage(DialogType.Warning, Lang.txtMsgLessThanZero);
                return false;
            }

            if (GetRollingCenterSourceHistory_RollingCardLst.Select(x => x.wICRAmount).Sum() > wAmount) {

                ShowMessage(DialogType.Warning, Lang.txtMsgMoreThanICRAmount);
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

        private ICommand _OnAddCardCommand;
        public ICommand OnAddCardCommand {
            get {

                _OnAddCardCommand = new RelayCommand(OnAddCard);

                return _OnAddCardCommand;
            }
        }
        private ICommand _DelCardCommand;
        public ICommand DelCardCommand {
            get {


                _DelCardCommand = new RelayCommand<object>((param) => OnDelCardCommand(param));

                return _DelCardCommand;
            }
        }
        #region Data Binding



        private string _wAgentCName = "";
        public string wAgentCName {
            get {
                return _wAgentCName;
            }
            set {
                Set(() => wAgentCName, ref _wAgentCName, value);
            }

        }

        private string _wRefNo = "";
        public string wRefNo {
            get {
                return _wRefNo;
            }
            set {
                Set(() => wRefNo, ref _wRefNo, value);
            }

        }

        private decimal _wAmount = 0;
        public decimal wAmount {
            get {
                return _wAmount;
            }
            set {
                Set(() => wAmount, ref _wAmount, value);

            }

        }

        private decimal _wBalance = 0;
        public decimal wBalance {
            get {
                return _wBalance;
            }
            set {
                Set(() => wBalance, ref _wBalance, value);
            }

        }

        private decimal _wRolling = 0;
        public decimal wRolling {
            get {
                return _wRolling;
            }
            set {
                Set(() => wRolling, ref _wRolling, value);
                wBalance = wAmount - wRolling;
            }

        }


        private string _wCardCode = "";
        public string wCardCode {
            get {
                return _wCardCode;
            }
            set {
                Set(() => wCardCode, ref _wCardCode, value);
            }

        }

        private string __wCurrCode = "";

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


        private DataList<GetRollingCenterSourceHistory_RollingCardResult> _GetRollingCenterSourceHistory_RollingCardLst;

        public DataList<GetRollingCenterSourceHistory_RollingCardResult> GetRollingCenterSourceHistory_RollingCardLst {
            get {
                if (_GetRollingCenterSourceHistory_RollingCardLst == null)
                    _GetRollingCenterSourceHistory_RollingCardLst = new DataList<GetRollingCenterSourceHistory_RollingCardResult>();
                return _GetRollingCenterSourceHistory_RollingCardLst;
            }
            set {
                Set(() => GetRollingCenterSourceHistory_RollingCardLst, ref _GetRollingCenterSourceHistory_RollingCardLst, value);
            }

        }

        private GetRollingCenterSourceHistory_RollingCardResult _selectedRollCard;
        public GetRollingCenterSourceHistory_RollingCardResult selectedRollCard {
            get {
                if (_selectedRollCard == null)
                    _selectedRollCard = new GetRollingCenterSourceHistory_RollingCardResult();

                return _selectedRollCard;
            }
            set {

                Set(() => selectedRollCard, ref _selectedRollCard, value);
                if (selectedRollCard != null) {
                    selectedRollCard.PropertyChanged -= selectedRollCard_PropertyChanged;
                    selectedRollCard.PropertyChanged += selectedRollCard_PropertyChanged;

                }

            }
        }

        private GetRollingCenterSourceHistoryICR_RollingCardResult _ICRRst;
        public GetRollingCenterSourceHistoryICR_RollingCardResult ICRRst {
            get {
                if (_ICRRst == null)
                    _ICRRst = new GetRollingCenterSourceHistoryICR_RollingCardResult();

                return _ICRRst;
            }
            set {

                Set(() => ICRRst, ref _ICRRst, value);


            }
        }
        #endregion

        #region Function


        private async void SaveData(bool IsPrint = false) {
            IsBusy = true;
            try {
                char _TryRun = 'Y';

                TransferModel pTM = new TransferModel();

                pTM.wMainCompNo = LoginInfo.wCompMainNo;
                pTM.wMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                pTM.wMainCounter = LoginInfo.wCounterMain;

                pTM.wCompNo = LoginInfo.wCompNo;
                pTM.wCageCodeIn = LoginInfo.wCageCodeIn;
                pTM.wCounter = LoginInfo.wCounter;

                pTM.wUpdBy = UpdateUserRid;
                pTM.wAuthBy = UpdateAuthRid;
                pTM.wAgentCodeIn = ICRRst.wAgentCodeIn;
                pTM.wCheckGuid = 'Y';

                //----------------------------------------------------------------//
                string _Remark = string.Concat("[" + ICRRst.wAgentCode_Display, " ", "離場存回 ", Lang.global_txtAmount10k, " ", Convert_10K((wAmount - wBalance)), " ", SysInfo.CurrencyList.Where(q => q.wCurrCode == ICRRst.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wCName).FirstOrDefault(), "]");

                pTM.wDepositor = ICRRst.wAgentCName;
                pTM.wFuncCd = FunctionCd;
                pTM.TransferDtl = new List<TransferModelDtl>();
                pTM.wSearchOverSea = 'N';
                pTM.wRemark = wRemark;
                pTM.wSMSRemark = "";
                pTM.wRateBase = 'D';
                pTM.wCanVoid = 'Y';


                List<Share.Models.RollingCentreChipIModel> _RollingXML = new List<Share.Models.RollingCentreChipIModel>() {
                    new Share.Models.RollingCentreChipIModel() {
                        wBatchGuid = ICRRst.wBatchGuid,
                        wGuid = ICRRst.wICRGuid,
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wRollTranNo = ICRRst.wRefNo,
                        wAgentCodeIn = ICRRst.wAgentCodeIn,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wAuthBy = base.UpdateAuthRid ?? 0,
                        wCurrCode = ICRRst.wCurrCode,
                        wChip = (wAmount - wBalance),
                        wRefNo = ICRRst.wICRRefNo,
                        wCashChip = 0,
                        wSuspend = 'N',
                        wRemark=wRemark
                    }
                };

                List<Share.Models.RollingCentreChipIDtlModel> _RollingDtlXML = new List<Share.Models.RollingCentreChipIDtlModel>();
                foreach (var item in GetRollingCenterSourceHistory_RollingCardLst.Where(x => x.wICRAmount > 0)) {
                    _RollingDtlXML.Add(new RollingCentreChipIDtlModel {
                        wCardCode = item.wCardCode,
                        wRollTranNo = string.IsNullOrEmpty(item.wRefNo) ? "-1" : item.wRefNo,
                        wRolling = item.wICRAmount,
                        wRemark = item.wRemark
                    });
                }

                SetRollingCentreChipI_WithdrawRt rt = new SetRollingCentreChipI_WithdrawRt() {

                    pRollingXML = _RollingXML.ToArray(),
                    pRollingDtlXML = _RollingDtlXML.ToArray(),
                    pTryRun = _TryRun

                };

                SetRollingCentreChipI_WithdrawRp _rp = await _repository.SetRollingCentreChipI_WithdrawAsync(rt);


                if (_rp.ErrCode == 0) {
                    TransferCentreModel pTCM = new TransferCentreModel();
                    pTCM.pTM = pTM;


                    pTCM.TransferCentreResult = new System.Collections.ObjectModel.ObservableCollection<Base.BaseService.SetTransferCentreResult>();

                    if (_rp.wLst != null)
                        _rp.wLst.ToList().ForEach(e => {
                            Base.BaseService.SetTransferCentreResult _castedResult = e.CastWithPropertyNames<Base.BaseService.SetTransferCentreResult>();
                            _castedResult.wCName = e.wCname;
                            _castedResult.wCardCode = e.wCardCode;
                            _castedResult.wRolling = e.wRolling;
                            _castedResult.wKey = e.wKey;
                            pTCM.TransferCentreResult.Add(_castedResult);
                        });
                    //_rp.wLst.ToList().ForEach(e => pTCM.TransferCentreResult.Add(e.CastWithPropertyNames<Base.BaseService.SetTransferCentreResult>()));


                    bool rtn = CreatePopup(typeof(RollsMary.Rolling.View.Popup.PopupRollingTransferCentreView), "COUNTERROLLINGCHECKOUT", pTCM);

                    pTCM.pTM.wAuthBy = __UpdateAuthRid;

                    if (rtn) {
                        rt.pTryRun = 'N';
                        SetRollingCentreChipI_WithdrawRp _rp_Confirm = await _repository.SetRollingCentreChipI_WithdrawAsync(rt);
                        if (_rp_Confirm.ErrCode == 0) {
                            if (IsPrint) {
                                if (pTCM.TransferCentreResult != null && pTCM.TransferCentreResult.Count > 0) {
                                    //方法裏有close
                                    foreach (var item in _rp_Confirm.wLst) {
                                        await BaseSinglePrint(item.RowID ?? -1, TransferType.CHIP.ToString());
                                    }


                                }
                            }

                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp_Confirm.msg);
                        }
                        PopupClose(true);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_btnCancel);
                        //PopupClose(false);
                    }
                    
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                }

            } finally {
                IsBusy = false;

            }
        }

        private async void LoadRollingCard(string pBatchGuid) {
            try {

                GetRollingCenterSourceHistoryRt _rt = new GetRollingCenterSourceHistoryRt() {
                    pBatchGuid = pBatchGuid

                };

                GetRollingCenterSourceHistory_RollingCardRp _a = await _repository.GetRollingCenterSourceHistory_RollingCardAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {


                    this.GetRollingCenterSourceHistory_RollingCardLst = new DataList<GetRollingCenterSourceHistory_RollingCardResult>(_a.wLst);

                    foreach (var rst in GetRollingCenterSourceHistory_RollingCardLst) {
                        if (wCardCode == rst.wCardCode) {
                            rst.wICRAmount = wAmount;
                            wBalance = 0;
                            break;
                        }
                    }

                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }

        }

        private async void LoadICR(string pBatchGuid, string pRefNo, string pSourceType) {

            try {

                GetRollingCenterSourceHistoryICR_RollingCardRt _rt = new GetRollingCenterSourceHistoryICR_RollingCardRt() {
                    pBatchGuid = pBatchGuid,
                    pRefNo = pRefNo,
                    pSourceType = pSourceType

                };

                GetRollingCenterSourceHistoryICR_RollingCardRp _a = await _repository.GetRollingCenterSourceHistoryICR_RollingCardAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {

                    GetRollingCenterSourceHistoryICR_RollingCardResult _rst = new GetRollingCenterSourceHistoryICR_RollingCardResult();
                    _rst = _a.wLst.FirstOrDefault();

                    wRefNo = _rst.wICRRefNo;
                    wAgentCName = _rst.wAgentCode_Display;
                    wCurrCode = _rst.wCurrCode;
                    wAmount = _rst.wICRAmount;
                    wBalance = _rst.wICRAmount;
                    wCardCode = _rst.wCardCode;
                    wRolling = 0;

                    ICRRst = _rst;

                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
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

        private async void OnAddCard() {


            //int _SeqNo = 0;

            if (GetRollingCenterSourceHistory_RollingCardLst.Count > 0) {
                if (GetRollingCenterSourceHistory_RollingCardLst.Where(x => x.wCardCode == "").Any()) {
                    ShowMessage(DialogType.Warning, Lang.msgFillCardNo);
                    return;
                }
                // _SeqNo = GetRollingCenterSourceHistory_RollingCardLst.Max(x => x.wSeqNo) + 1;
            }

            List<RollingCardCodeModel> _cardLst = new List<RollingCardCodeModel>();

            foreach (var item in GetRollingCenterSourceHistory_RollingCardLst) {
                _cardLst.Add(new RollingCardCodeModel {

                    RowID = item.wRefRid,
                    wCardCode = item.wCardCode,
                    //wCardCode_Len = item.wCardCode.Replace('R', '0').Length,
                    wCompNo = item.wCompNo
                    //wGameType = 'Y'


                });
            }

            GetCardCodeV2Rt _rt = new GetCardCodeV2Rt {
                pAgentCodeIn = ICRRst.wAgentCodeIn,
                pCompNo = LoginInfo.wCompNo,
                pCardCodeXML = _cardLst.ToArray(),
                pType = wCurrCode == "CNY" ? "APLAY_CNY" : wCurrCode
            };

            GetCardCodeV2Rp _a = await _repository.GetCardCodeV2Async(_rt);
            if (_a.msg == "OK" && _a.wRecordCount > 0) {
                GetCardCodeV2Result _rec = _a.wLst.FirstOrDefault();

                GetRollingCenterSourceHistory_RollingCardResult NewRst = new GetRollingCenterSourceHistory_RollingCardResult() {
                    wBatchGuid = ICRRst.wBatchGuid,
                    wAgentCName = ICRRst.wAgentCName,
                    wAgentCode = ICRRst.wAgentCode,
                    wAgentCodeIn = ICRRst.wAgentCodeIn,
                    wAgentCode_Display = ICRRst.wAgentCode_Display,
                    wRolling = 0,
                    wCardCode = _rec.wCardCode,
                    wCardStatus = 'O',
                    wCurrCode = ICRRst.wCurrCode,
                    wGuid = "",
                    wICRAmount = 0,
                    wRefNo = "",
                    wRollingKey = 0,
                    wIsEditable = true
                };
                GetRollingCenterSourceHistory_RollingCardLst.Add(NewRst);
                RaisePropertyChanged("GetRollingCenterSourceHistory_RollingCardLst");
            }
        }

        private void OnDelCardCommand(object pObject) {
            GetRollingCenterSourceHistory_RollingCardResult _rst = (GetRollingCenterSourceHistory_RollingCardResult)pObject;

            GetRollingCenterSourceHistory_RollingCardLst.Remove(GetRollingCenterSourceHistory_RollingCardLst.Where(w => w.wCardCode == _rst.wCardCode).FirstOrDefault());

            RaisePropertyChanged("GetRollingCenterSourceHistory_RollingCardLst");

        }

        private void selectedRollCard_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            GetRollingCenterSourceHistory_RollingCardResult SelectData = ((GetRollingCenterSourceHistory_RollingCardResult)sender);

            switch (e.PropertyName) {
                case "wICRAmount":

                    //if (wAmount - GetRollingCenterSourceHistory_RollingCardLst.Select(x => x.wICRAmount).Sum() < 0) {
                    //    SelectData.wICRAmount = 0;
                    //    ShowMessage(DialogType.Warning, Lang.msgNotEnoughBalance);
                    //} else {
                    wBalance = wAmount - GetRollingCenterSourceHistory_RollingCardLst.Select(x => x.wICRAmount).Sum();
                    //}

                    break;

                case "wCardCode":
                    if (GetRollingCenterSourceHistory_RollingCardLst.Where(x => x.wCardCode == SelectData.wCardCode).Count() > 1) {
                        SelectData.wCardCode = "";
                        ShowMessage(DialogType.Warning, Lang.msgRepeatCardCode);
                    }
                    break;
            }
        }
        #endregion




    }

}
