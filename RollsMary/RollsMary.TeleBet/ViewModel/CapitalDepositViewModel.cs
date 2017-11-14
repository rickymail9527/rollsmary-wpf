using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.TeleBet.ViewModel {
    public class CapitalDepositViewModel : Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CapitalDepositViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository _repository;
        #endregion private properties

        public CapitalDepositViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }

        private GetCustomerTelbV2Result _CustomerTelbV2Result = new GetCustomerTelbV2Result();

        public GetCustomerTelbV2Result CustomerTelbV2Result { get { return _CustomerTelbV2Result; } set { Set(() => CustomerTelbV2Result, ref _CustomerTelbV2Result, value); } }

        private GetTelebetTranDtlResult _TelebetTranDtlResult;

        public GetTelebetTranDtlResult TelebetTranDtlResult { get { return _TelebetTranDtlResult; } set { Set(() => TelebetTranDtlResult, ref _TelebetTranDtlResult, value); } }

        private GetTelebetTranInfoResult _GetTelebetTranInfo;
        public GetTelebetTranInfoResult GetTelebetTranInfo { get { return _GetTelebetTranInfo; } set { Set(() => GetTelebetTranInfo, ref _GetTelebetTranInfo, value); } }

        private decimal _wTelbBplayRatio;
        public decimal wTelbBplayRatio { get { return _wTelbBplayRatio; } set { Set(() => wTelbBplayRatio, ref _wTelbBplayRatio, value); RaisePropertyChanged("wTelbBplayRatioStr"); } }

        public string wTelbBplayRatioStr { get { return (TelbBPlayRatioOptLst.Options.Where(w => w.KeyID == (long)wTelbBplayRatio).Select(s => s.Title).FirstOrDefault() ?? ""); } }

        private decimal _wRollingAmt = 0;
        public decimal wRollingAmt {
            get { return _wRollingAmt; }
            set {
                Set(() => wRollingAmt, ref _wRollingAmt, value);
                decimal _tmpMaxIOUHoldAmt = (wRollingAmt * (100 - wRatio)) / 100;
                if (wMaxIOUHoldAmt != _tmpMaxIOUHoldAmt)
                    wMaxIOUHoldAmt = _tmpMaxIOUHoldAmt;
            }
        }

        private decimal _wMaxIOUHoldAmt = 0;
        public decimal wMaxIOUHoldAmt {
            get { return _wMaxIOUHoldAmt; }
            set {
                Set(() => wMaxIOUHoldAmt, ref _wMaxIOUHoldAmt, value);
                decimal _tmpRollingAmt = (wMaxIOUHoldAmt / (100 - wRatio)) * 100;
                if (wRollingAmt != _tmpRollingAmt)
                    wRollingAmt = _tmpRollingAmt;
            }
        }

        private decimal _wRatio = 0;
        public decimal wRatio {
            get { return _wRatio; }
            set {
                Set(() => wRatio, ref _wRatio, value);
                if (wRatio > 0)
                    Type = "B";
                else
                    Type = "A";

                decimal _tmpMaxIOUHoldAmt = (wRollingAmt * (100 - wRatio)) / 100;
                if (wMaxIOUHoldAmt != _tmpMaxIOUHoldAmt)
                    wMaxIOUHoldAmt = _tmpMaxIOUHoldAmt;

            }

        }

        private long _wSessionID = 0;
        public long wSessionID {
            get { return _wSessionID; }
            set {
                Set(() => wSessionID, ref _wSessionID, value);
                if (wSessionID > 0)
                    wIsEnabledBPlay = false;
                else
                    wIsEnabledBPlay = true;
            }

        }

        private long _wTelebetTranDtlRid = 0;
        public long wTelebetTranDtlRid {
            get { return _wTelebetTranDtlRid; }
            set {
                Set(() => wTelebetTranDtlRid, ref _wTelebetTranDtlRid, value);
                if (wTelebetTranDtlRid > 0)
                    wIsEnabledCapitalType = false;
                else
                    wIsEnabledCapitalType = true;
            }
        }

        private string _wChipCode;
        public string wChipCode { get { return _wChipCode; } set { Set(() => wChipCode, ref _wChipCode, value); } }

        private string _wCapitalType = "IOU";
        public string wCapitalType {
            get { return _wCapitalType; }
            set { Set(() => wCapitalType, ref _wCapitalType, value); }
        }

        private string _wRollTypeCode = "C";
        public string wRollTypeCode { get { return _wRollTypeCode; } set { Set(() => wRollTypeCode, ref _wRollTypeCode, value); } }

        private bool _wEnableRollAmount = true;
        public bool wEnbleRollAmount {
            get { return _wEnableRollAmount; }
            set { Set(() => wEnbleRollAmount, ref _wEnableRollAmount, value); }
        }

        private bool _wIsEnabledBPlay = true;
        public bool wIsEnabledBPlay {
            get { return _wIsEnabledBPlay; }
            set { Set(() => wIsEnabledBPlay, ref _wIsEnabledBPlay, value); }
        }

        private bool _wIsEnabledCapitalType = true;
        public bool wIsEnabledCapitalType {
            get { return _wIsEnabledCapitalType; }
            set { Set(() => wIsEnabledCapitalType, ref _wIsEnabledCapitalType, value); }
        }

        private string __isEasyBetNewFlow;
        public string IsEastBetNewFlow { get { return __isEasyBetNewFlow; } set { Set(() => IsEastBetNewFlow, ref __isEasyBetNewFlow, value); } }

        //private bool _wEnableChipCode = true;
        //public bool wEnableChipCode { get { return _wEnableChipCode; } set { Set(() => wEnableChipCode, ref _wEnableChipCode, value); } }

        private List<CurrencyModel> __CurrencyList;
        public List<CurrencyModel> CurrencyList {
            get {
                var listOfCurrency = new List<string> { "HKD", "CNY", "PHP" };
                return SysInfo.CurrencyList.Where(w => listOfCurrency.Contains(w.wCurrCode)).OrderBy(p => p.wCurrCode).ToList();
            }
            set {
                Set(() => CurrencyList, ref __CurrencyList, value);
            }
        }

        private string __Type;
        public string Type {
            get { return __Type; }
            set {
                Set(() => Type, ref __Type, value);
                RaisePropertyChanged("ChipTypeLst");
                wChipCode = ChipTypeLst.FirstOrDefault().Key;
            }
        }

        private string __ShowNewFlow;
        public string ShowNewFlow {
            get { return __ShowNewFlow; }
            set {
                Set(() => ShowNewFlow, ref __ShowNewFlow, value);
            }
        }

        public List<Option> ChipTypeLst {
            get {
                return Type == "B" ? CounterBalChipCodeTypeOptLst.Options_B.Where(w => w.Key.Contains(CustomerTelbV2Result.wTelbCurrCode ?? "HKD")).ToList() :
                  CounterBalChipCodeTypeOptLst.Options_A.Where(w => w.Key.Contains(CustomerTelbV2Result.wTelbCurrCode ?? "HKD")).ToList();
            }
        }

        public List<Option> CapitalTypeLst {
            get { return EasyBetCapitalTypeOptLst.Options.ToList(); }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CAPITALDEPOSIT;
            ModuleTitle = Lang.txtCapitalDeposit;
            PageActionType = ActionType.INSERT;

            SetDtlTitleName(Lang.txtCapitalDeposit);
            base.Set_ViewModel();
        }

        public override void Preload() {
            IsEastBetNewFlow = SysInfo.GetLoginInfoSysParam("IS_EASYBET_V2", "");
            LoadData();
            base.Preload();
        }

        private void LoadData() {
            if (ParamIn.bData is GetCustomerTelbV2Result) {

                CustomerTelbV2Result = ParamIn.bData as GetCustomerTelbV2Result;
                CustomerTelbV2Result.wTelbCustomerID = CustomerTelbV2Result.wTelbCustomerID;
                CustomerTelbV2Result.wTelbCurrCode = CustomerTelbV2Result.wTelbCurrCode;
                wTelbBplayRatio = CustomerTelbV2Result.wTelbBPlayRatio;

            } else if (ParamIn is Model.TelebetModel) {
                CustomerTelbV2Result.wAgentCodeIn = ((Model.TelebetModel)ParamIn).bAgentCodeIn;
                CustomerTelbV2Result.wAgentCode = ((Model.TelebetModel)ParamIn).wAgentCode;
                CustomerTelbV2Result.RowID = ((Model.TelebetModel)ParamIn).wCustomerRid;
                CustomerTelbV2Result.wTelbCustomerID = ((Model.TelebetModel)ParamIn).wTelbCustomerID ?? ((Model.TelebetModel)ParamIn).wCustomerID;
                CustomerTelbV2Result.wTelbCurrCode = ((Model.TelebetModel)ParamIn).wTelbCurrCode ?? ((Model.TelebetModel)ParamIn).wCurrCode;
                CustomerTelbV2Result.wCustCName = ((Model.TelebetModel)ParamIn).wCustCName;

                Type = (((Model.TelebetModel)ParamIn).bFlowCd == "TelebetB_V2") ? "B" : "A";
                ShowNewFlow = (((Model.TelebetModel)ParamIn).bFlowCd == "TelebetB_V2") ? "N" : "Y";

                wTelbBplayRatio = ((Model.TelebetModel)ParamIn).wTelbBPlayRatio;
                wSessionID = ((Model.TelebetModel)ParamIn).wSessionID;
                wChipCode = ChipTypeLst.FirstOrDefault().Key;//((Model.TelebetModel)ParamIn).wChipCode;
                //wEnableChipCode = (((Model.TelebetModel)ParamIn).wIsAddCapital == "Y") ? false : true;
                wRollingAmt = ((Model.TelebetModel)ParamIn).wAmount;
                wTelebetTranDtlRid = ((Model.TelebetModel)ParamIn).wTelebetTranDtlRid;
                if (IsEastBetNewFlow == "Y" && ((Model.TelebetModel)ParamIn).bFlowCd != "TelebetB_V2") {
                    wRatio = ((Model.TelebetModel)ParamIn).wRatio;
                }
                if (wTelebetTranDtlRid != null)
                    LoadDetail();
            }

        }

        private async void LoadDetail() {
            GetTelebetTranDtlRt _rt = new GetTelebetTranDtlRt() { pRowID = wTelebetTranDtlRid };
            GetTelebetTranDtlRp _rp = await _repository.GetTelebetTranDtl(_rt);
            if (_rp.wLst.Count() > 0) {
                TelebetTranDtlResult = _rp.wLst.FirstOrDefault();
                if (IsEastBetNewFlow == "Y") {
                    if (!string.IsNullOrEmpty(TelebetTranDtlResult.wIOURefNo) ||
                    !string.IsNullOrEmpty(TelebetTranDtlResult.wGuid))
                        wEnbleRollAmount = false;
                    else
                        wEnbleRollAmount = true;

                    if (TelebetTranDtlResult.wTelebetTranRid > 0)
                        wIsEnabledBPlay = false;
                    else
                        wIsEnabledBPlay = true;

                    if (!string.IsNullOrEmpty(TelebetTranDtlResult.wIOURefNo))
                        wCapitalType = "IOU";
                    else
                        wCapitalType = "CASH";

                } else {
                    if (!string.IsNullOrEmpty(TelebetTranDtlResult.wHoldRefNo) || !string.IsNullOrEmpty(TelebetTranDtlResult.wIOURefNo) ||
                        !string.IsNullOrEmpty(TelebetTranDtlResult.wGuid) || !string.IsNullOrEmpty(TelebetTranDtlResult.wBPlayRefNo))
                        wEnbleRollAmount = false;
                    else
                        wEnbleRollAmount = true;
                }
            }
        }

        //private async void Cal_Commission() {
        //    if (string.IsNullOrEmpty(TelebetTranDtlResult.wIOURefNo) &&
        //            string.IsNullOrEmpty(TelebetTranDtlResult.wGuid) && wSessionID == 0) {

        //        GetBPlayCommRp _u = await _repository.GetBPlayCommAsync(new GetBPlayCommRt() {
        //            pCompNo = LoginInfo.wCompNo,
        //            bCageCodeIn = LoginInfo.wCageCodeIn,
        //            pCapitalType = BPlayTranDtlData.wCapitalType,
        //            pCustType = BPlayTranDtlData.wCustType ?? 'N',
        //            pAgentRatio = BPlayTranRatioData.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).Select(s => s.wRatio).FirstOrDefault(),
        //            pCurDateTime = BPlayTranDtlData.wCurDateTime,
        //            pChipCode = BPlayTranDtlData.wChipCode,
        //            pCurrCode = BPlayTranDtlData.wCustCurrCode,
        //            pPlayType = BPlayTranDtlData.wPlayType,
        //            pAgentCodeIn = UcAgentVM.wAgentCodeIn,
        //            pIsSecretPlay = BPlayTranDtlData.wIsSecretPlay
        //        });


        //        if (_u.wRecordCount > 0) {
        //            wCommRate = _u.wLst.FirstOrDefault().wCommRate;
        //            wDrinkRate = _u.wLst.FirstOrDefault().wConsumeRate;
        //        } else {
        //            wCommRate = 0;
        //            wDrinkRate = 0;
        //        }
        //    }
        //}

        public override bool Before_SaveCommand() {
            if (wChipCode == null) {
                ShowMessage(DialogType.Caution, Lang.msgNeedValue + Lang.wChipCode);
                return false;
            }

            if (wRollingAmt <= 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrAmountSmallerThanZero);
                return false;
            }
            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {
            if (_wTelebetTranDtlRid != 0) {
                if (TelebetTranDtlResult.RowID != null)
                    UpdateDetail();
            } else
                SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_CloseCommand(PopupResultType pResult) {
            base.Run_CloseCommand(pResult);
            CallFlow();
        }

        private async void UpdateDetail() {

            TelebetTranDtlResult.wAmount = wRollingAmt;

            SetTelebetTranDtlRp _setRp = await _repository.SetProcessTelebetTranDtl(new SetProcessTelebetTranDtlRt() {
                pData = TelebetTranDtlResult,
                pSessionID = wSessionID,
                bActionType = 'U',
                pIsEastBetNewFlow = IsEastBetNewFlow
            }, 'U');

            if (_setRp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _setRp.msg);
            }

        }

        private async void SaveData() {
            GetTelebetTranInfo = new GetTelebetTranInfoResult();
            GetTelebetTranInfo.wAgentCodeIn = CustomerTelbV2Result.wAgentCodeIn;
            GetTelebetTranInfo.wAgentCode_Old = CustomerTelbV2Result.wAgentCode;
            GetTelebetTranInfo.wAmount = wRollingAmt;
            GetTelebetTranInfo.wCompNo = LoginInfo.wCompNo;
            GetTelebetTranInfo.wCageCodeIn = LoginInfo.wCageCodeIn;
            GetTelebetTranInfo.wChipCode = wChipCode;
            GetTelebetTranInfo.wAmount_C = 0;
            GetTelebetTranInfo.wAmount_CI = 0;
            GetTelebetTranInfo.wAmount_I = 0;
            GetTelebetTranInfo.wAmount_MI = 0;
            GetTelebetTranInfo.wAmount_S = 0;
            GetTelebetTranInfo.wCurrCode = CustomerTelbV2Result.wTelbCurrCode;
            GetTelebetTranInfo.wCustomerID = CustomerTelbV2Result.wTelbCustomerID;
            GetTelebetTranInfo.wCustCName = CustomerTelbV2Result.wCustCName;
            GetTelebetTranInfo.wCustomerRid = CustomerTelbV2Result.RowID;
            GetTelebetTranInfo.wRollTranRid = 0;
            GetTelebetTranInfo.wSessionID = wSessionID;
            GetTelebetTranInfo.wTelbTranVer = 2;
            GetTelebetTranInfo.wTelebetTranDtlRid = 0;
            GetTelebetTranInfo.wTelebetTranRid = 0;
            if (IsEastBetNewFlow == "Y") {
                GetTelebetTranInfo.wSysStage = "201";
                GetTelebetTranInfo.wRatio = wRatio;
            } else {
                GetTelebetTranInfo.wSysStage = "1";
            }
            GetTelebetTranInfo.wType = "FUND_IN";
            GetTelebetTranInfo.wUpdBy = base.UpdateUserRid ?? 0;

            SetProcessTelebetTranRp _rp = await _repository.SetProcessTelebetTran(GetTelebetTranInfo, IsEastBetNewFlow, 'I');


            if (_rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
            }


        }

        private void CallFlow() {
            int _SpNextSeq = 3;
            if (IsEastBetNewFlow == "Y") {
                if (wCapitalType == "CASH")
                    _SpNextSeq = 4;
            }
            if (IsFlow) {
                Set_FlowPage(new FlowModel() {
                    bFunctionCd = FunctionCd,
                    bFlowCd = FlowCd,
                    bActionType = ActionType.EDIT
                }, !(PageActionType == ActionType.INSERT), _SpNextSeq);
            }
        }
    }
}
