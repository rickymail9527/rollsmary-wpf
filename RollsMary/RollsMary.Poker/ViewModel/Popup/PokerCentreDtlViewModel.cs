using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Poker.ViewModel.Popup {
    public class PokerCentreDtlViewModel : ViewModelBase {

        //CleanUp Action
        public override void Cleanup() {
            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerCentreDtlViewModel>(TypeKey);
        }

        #region properties
        private IPokerRepository _repository;
        private bool __ConfirmSave = false;
        #endregion

        #region public function
        public PokerCentreDtlViewModel(IPokerRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POKERCENTREDTL;

            base.Set_ViewModel();
        }
        public override void Preload() {
            //PokerTranCentreRequestResult = ((GetPokerTranCentreRequestResult)ParamIn.bData).CastWithPropertyNames<GetPokerTranCentreRequestResult>();  //2019-04-24 改為縱GetPokerTranCentreRequestByRowID獲取
            ModuleTitle = Lang.typeSCMV3TELBAPPROVALINFO_Core;
            TitleName = Lang.typeSCMV3TELBAPPROVALINFO_Core;
            HideColumns = "0,5";
            if (((GetPokerTranCentreRequestResult)ParamIn.bData).RecType == "FUND_OUT" || ((GetPokerTranCentreRequestResult)ParamIn.bData).RecType == "CREDIT") {
                ModuleTitle = Lang.txtPokerApproveFoundOut;
                TitleName = Lang.txtPokerApproveFoundOut;
                AmountTitle = Lang.txtRequestPokerFoundOutAmt;
                FactChipAmtTitle = Lang.txtFoundOutAmt;
                IsFoundIn = false;
                IsShowReturnBtn = true;
                HideColumns = "";
            }
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            decimal? checkAmt = 0;
            if (IsFoundIn) {
                //2019-05-16 Fix 現金買碼不能SAVE, PokerTranCentreResponseECHIPResult爲Null問題
                decimal _crAmount = (PokerTranCentreResponseECHIPResult?.Where(w => w.TranType == "CR" && w.IsVoid != 'Y').Sum(s => s.Amount.Value)) ?? 0;
                decimal _csAmount = (PokerTranCentreResponseECHIPResult?.Where(w => w.TranType == "CS" && w.IsVoid != 'Y').Sum(s => s.Amount.Value)) ?? 0;
                decimal _EIOUAmount = (PokerTranCentreResponseAllResult?.Where(w => w.RecType == "EIOU" && w.TranType.EndsWith("O") && w.IsVoid != 'Y').Sum(s => s.Amount.Value)) ?? 0;
                checkAmt = CapitalCashAmt + NoCommAmt + _crAmount - _csAmount + _EIOUAmount;
                if (((PokerTranCentreRequestResult.ReqChipBAmt ?? 0) + (PokerTranCentreRequestResult.ReqIOUAmt ?? 0) + (PokerTranCentreRequestResult.ReqCashAmt ?? 0) + (PokerTranCentreRequestResult.ReqNoCommAmt ?? 0)) != (checkAmt ?? 0)) {
                    ShowMessage(DialogType.Warning, Lang.msgPokerFoundInAmtErr);
                    return false;
                }
            } else {
                checkAmt = PokerTranCentreResponseECHIPResult?.Where(w => w.TranType == "CS" && w.IsVoid != 'Y').Sum(s => s.Amount.Value) - PokerTranCentreResponseECHIPResult?.Where(w => w.TranType == "CR" && w.IsVoid != 'Y').Sum(s => s.Amount.Value) + PokerTranCentreResponseAllResult?.Where(w => w.RecType == "EIOU" && w.TranType.EndsWith("R") && w.IsVoid != 'Y').Sum(s => s.Amount.Value);
                if ((PokerTranCentreRequestResult.Amount ?? 0) != (checkAmt ?? 0)) {
                    ShowMessage(DialogType.Warning, Lang.msgPokerFoundOutAmtErr);
                    return false;
                }
                if (((GetPokerTranCentreRequestResult)ParamIn.bData).RecType == "FUND_OUT") {
                    if ((PokerTranCentreResponseECHIPResult?.Where(w => w.TranType == "CS" && w.IsVoid != 'Y').Sum(s => s.Amount.Value) - PokerTranCentreResponseECHIPResult?.Where(w => w.TranType == "CR" && w.IsVoid != 'Y').Sum(s => s.Amount.Value))
                        != (PokerTranCentreResponseHOLDResult?.Where(w => w.TranType == "CS" && w.IsVoid != 'Y').Sum(s => s.Amount.Value) - PokerTranCentreResponseHOLDResult?.Where(w => w.TranType == "CR" && w.IsVoid != 'Y').Sum(s => s.Amount.Value))) {
                        ShowMessage(DialogType.Warning, Lang.msgCHIPBDefHOLD);
                        return false;
                    }
                }
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override async void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success && pFunctionCd == ViewModelCode.POKERCENTRCONFIRM) {
                var rp = await _repository.SetPokerTranCentreApprovalAsync(new SetPokerTranCentreApprovalRt {
                    pRowid = ((GetPokerTranCentreRequestResult)ParamIn.bData).RowID.Value,
                    pStatus = "CONFIRM",
                    pFundAmt = FactChipAmt,
                    pCapitalCashAmt = CapitalCashAmt,
                    pNoCommAmt = NoCommAmt,
                    pUpdBy = base.UpdateUserRid ?? 0
                });

                if (rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + rp.msg);
                }
            } else if (pFunctionCd == ViewModelCode.TRANSFERALLTRAN && pRtnType == PopupResultType.Success) {
                LoadData();
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }


        #endregion

        #region getter and setter

        //true  買碼 ，false 退碼
        private bool _IsFoundIn = true;
        public bool IsFoundIn {
            get { return _IsFoundIn; }
            set {
                Set(() => IsFoundIn, ref _IsFoundIn, value);
            }
        }

        private bool _IsNormReq = true;
        public bool IsNormReq {
            get { return _IsNormReq; }
            set {
                Set(() => IsNormReq, ref _IsNormReq, value);
            }
        }

        private bool _IsShowReturnBtn = false;
        public bool IsShowReturnBtn {
            get { return _IsShowReturnBtn; }
            set {
                Set(() => IsShowReturnBtn, ref _IsShowReturnBtn, value);
            }
        }

        private string _AmountTitle = Lang.txtRequestPokerAmt;
        public string AmountTitle {
            get { return _AmountTitle; }
            set {
                Set(() => AmountTitle, ref _AmountTitle, value);
            }
        }

        private decimal _FactChipAmt;
        public decimal FactChipAmt {
            get { return _FactChipAmt; }
            set {
                Set(() => FactChipAmt, ref _FactChipAmt, value);
                if (!IsFoundIn) {
                    PokerTranCentreRequestResult.ChipAmt = value;
                    PokerTranCentreRequestResult.Amount = value;
                }
            }
        }

        private string _FactChipAmtTitle = Lang.txtPokerCapitalAmt;
        public string FactChipAmtTitle {
            get { return _FactChipAmtTitle; }
            set {
                Set(() => FactChipAmtTitle, ref _FactChipAmtTitle, value);
            }
        }

        private decimal _CapitalCashAmt;
        public decimal CapitalCashAmt {
            get { return _CapitalCashAmt; }
            set {
                Set(() => CapitalCashAmt, ref _CapitalCashAmt, value);
                RaisePropertyChanged("FundAmt");
                RaisePropertyChanged("IsFundAmtLTReqAmt");
            }
        }

        private decimal _NoCommAmt;
        public decimal NoCommAmt {
            get { return _NoCommAmt; }
            set {
                Set(() => NoCommAmt, ref _NoCommAmt, value);
                RaisePropertyChanged("FundAmt");
                RaisePropertyChanged("IsFundAmtLTReqAmt");
            }
        }

        private decimal _FundAmt;
        public decimal FundAmt {
            get { return (PokerTranCentreRequestResult?.FundAmt ?? 0) + _CapitalCashAmt + _NoCommAmt; }
            set {
                Set(() => FundAmt, ref _FundAmt, value);
            }
        }

        private bool _IsFundAmtLTReqAmt = false;
        public bool IsFundAmtLTReqAmt {
            get { return FundAmt > PokerTranCentreRequestResult?.Amount; }
            set {
                Set(() => IsFundAmtLTReqAmt, ref _IsFundAmtLTReqAmt, value);
            }
        }

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private string __batchGuid = "";

        private ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> _PokerTranCentreResponseECHIPResult;
        public ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> PokerTranCentreResponseECHIPResult {
            get { return _PokerTranCentreResponseECHIPResult; }
            set {
                Set(() => PokerTranCentreResponseECHIPResult, ref _PokerTranCentreResponseECHIPResult, value);
            }
        }

        private ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> _PokerTranCentreResponseEIOUResult;
        public ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> PokerTranCentreResponseEIOUResult {
            get { return _PokerTranCentreResponseEIOUResult; }
            set {
                Set(() => PokerTranCentreResponseEIOUResult, ref _PokerTranCentreResponseEIOUResult, value);
            }
        }

        private ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> _PokerTranCentreResponseHOLDResult;
        public ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> PokerTranCentreResponseHOLDResult {
            get { return _PokerTranCentreResponseHOLDResult; }
            set {
                Set(() => PokerTranCentreResponseHOLDResult, ref _PokerTranCentreResponseHOLDResult, value);
            }
        }

        private ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> _PokerTranCentreResponseAllResult;
        public ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> PokerTranCentreResponseAllResult {
            get { return _PokerTranCentreResponseAllResult; }
            set {
                Set(() => PokerTranCentreResponseAllResult, ref _PokerTranCentreResponseAllResult, value);
            }
        }

        private GetPokerTranCentreRequestByRowIDResult _pokerTranCentreRequestResult;
        public GetPokerTranCentreRequestByRowIDResult PokerTranCentreRequestResult {
            get { return _pokerTranCentreRequestResult; }
            set {
                Set(() => PokerTranCentreRequestResult, ref _pokerTranCentreRequestResult, value);
            }
        }
        #endregion


        #region icommand
        private ICommand _addFinacialCentreCommand;
        public ICommand AddFinacialCentreCommand {
            get {
                if (_addFinacialCentreCommand == null) {
                    _addFinacialCentreCommand = new RelayCommand<object>((param) => OnAddFinacialCentre(param));
                }
                return _addFinacialCentreCommand;
            }
        }

        private ICommand _addMarkerCommand;
        public ICommand AddMarkerCommand {
            get {
                if (_addMarkerCommand == null) {
                    _addMarkerCommand = new RelayCommand<object>((param) => OnAddMarker(param));
                }
                return _addMarkerCommand;
            }
        }

        private ICommand _ReturnGrid;
        public ICommand ReturnGrid {
            get {
                if (_ReturnGrid == null) {
                    _ReturnGrid = new RelayCommand<object>((param) => ReturnData(param));
                }
                return _ReturnGrid;
            }
        }

        private ICommand _PopDetail;
        public ICommand PopDetail {
            get {
                if (_PopDetail == null) {
                    _PopDetail = new RelayCommand<object>((param) => OnPopDetail(param));
                }
                return _PopDetail;
            }
        }
        #endregion

        #region private function
        private void OnPopDetail(object pRecord) {
            CreatePopup_TransferAllTran(((GetPokerTranCentreResponse_ByRowIDResult)pRecord).UUID);
        }

        private void OnAddMarker(object param) {
            FinancialCentreModel _param = new FinancialCentreModel() {
                bFunctionCd = ViewModelCode.POKERCENTREDTL,
                bActionType = ActionType.INSERT,
                bAgentCodeIn = ((GetPokerTranCentreRequestResult)ParamIn.bData).AgentCodeIn,
                bMsg = ((GetPokerTranCentreRequestResult)ParamIn.bData).CurrCode + ";" + ((GetPokerTranCentreRequestResult)ParamIn.bData).ReqIOUAmt.ToString() + ";" + ((GetPokerTranCentreRequestResult)ParamIn.bData).AgentCName + ";" + ((GetPokerTranCentreRequestResult)ParamIn.bData).CardCode,
                //bRefNo = ((GetPokerTranCentreRequestResult)ParamIn.bData).RefNo,
                bData = new ModelBase { bRowID = ((GetPokerTranCentreRequestResult)ParamIn.bData).RowID.Value, bType = "EIOU" },
                wRollingBatchGuid = __batchGuid,
                wRollingCentreRefNo = "",
                wRollingCentrePlayType = "P",
                wRateType = 'D',
                wRollingAgentCodeIn = ((GetPokerTranCentreRequestResult)ParamIn.bData).AgentCodeIn,
                RollingDtl = new TransferRollingModel {
                    wCurrCode = ((GetPokerTranCentreRequestResult)ParamIn.bData).CurrCode,
                    wChipCode = "HKD",
                    wRateType = 'D',
                    wIsSkipNation = 'N',
                    wSettleCurrCode = ((GetPokerTranCentreRequestResult)ParamIn.bData).CurrCode
                }
            };
            CreatePopup("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlV2View", "", _param, true, ActionType.INSERT);
            LoadData();
        }

        private void OnAddFinacialCentre(object param) {
            CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "",
                new FinancialCentreModel() {
                    bFunctionCd = ViewModelCode.POKERCENTREDTL,
                    bActionType = ActionType.INSERT,
                    pDisplayType = IsFoundIn ? FinancialDisplayType.CHIP_B_WITHDRAWAL : FinancialDisplayType.CHIP_B_DEPOSIT,
                    bAgentCodeIn = ((GetPokerTranCentreRequestResult)ParamIn.bData).AgentCodeIn,
                    wCurrCode = ((GetPokerTranCentreRequestResult)ParamIn.bData).CurrCode,
                    wAmount = IsFoundIn ? ((GetPokerTranCentreRequestResult)ParamIn.bData).ReqChipBAmt.Value : 0,
                    wFinancialServiceType = IsFoundIn ? "WITHDRAWAL" : "DEPOSIT",
                    bMsg = ((GetPokerTranCentreRequestResult)ParamIn.bData).AgentCName + ";" + ((GetPokerTranCentreRequestResult)ParamIn.bData).CardCode,
                    //bRefNo = ((GetPokerTranCentreRequestResult)ParamIn.bData).RefNo,
                    bData = new ModelBase { bRowID = ((GetPokerTranCentreRequestResult)ParamIn.bData).RowID.Value, bType = ((string)param == "HOLD" ? "HOLD_STORE" : "ECHIP_B") },
                    wRollingBatchGuid = __batchGuid,
                    wRollingCentreRefNo = "",
                    wRollingCentrePlayType = "P",
                    wRollingAgentCodeIn = ((GetPokerTranCentreRequestResult)ParamIn.bData).AgentCodeIn,
                    RollingDtl = new TransferRollingModel {
                        wCurrCode = ((GetPokerTranCentreRequestResult)ParamIn.bData).CurrCode,
                        wChipCode = "HKD",
                        wRateType = 'D',
                        wIsSkipNation = 'N',
                        wSettleCurrCode = ((GetPokerTranCentreRequestResult)ParamIn.bData).CurrCode
                    }
                }, true, ActionType.INSERT);
            LoadData();
        }

        private void ReturnData(object pRecord) {
            CreatePopup("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerReturnDtlView", "", new ModelBase() {
                bRowID = ((GetPokerTranCentreRequestResult)ParamIn.bData).RowID.Value,
                bData = new { RowID = ((GetPokerTranCentreResponse_ByRowIDResult)pRecord).TranRefRID },
                bFunctionCd = ViewModelCode.MARKERRETURNDTL,
                bActionType = ActionType.EDIT,
                bType = ViewModelCode.POKERCENTREDTL,
                bMsg = "EIOU",
            }, true, ActionType.EDIT);
            LoadData();
        }


        private async void LoadData() {
            IsBusy = true;
            try {
                GetPokerTranCentreRequestByRowIDRp _rpPoker = await _repository.GetPokerTranCentreRequestByRowIDAsync(
                    new GetPokerTranCentreRequestByRowIDRt { pRowID = ((GetPokerTranCentreRequestResult)ParamIn.bData).RowID.Value });
                if (string.IsNullOrWhiteSpace(_rpPoker.msg) || _rpPoker.msg == "OK") {
                    if (_rpPoker.wRecordCount > 0) {
                        PokerTranCentreRequestResult = _rpPoker.wLst.FirstOrDefault();
                        __batchGuid = PokerTranCentreRequestResult.RollingCentreBatchGuid == "" ? GenGuid("PATA") : PokerTranCentreRequestResult.RollingCentreBatchGuid;

                        IsNormReq = PokerTranCentreRequestResult.ReqNoCommAmt == 0;

                        if (CapitalCashAmt == 0) {
                            CapitalCashAmt = PokerTranCentreRequestResult.ReqCashAmt ?? 0;
                        }

                        if (NoCommAmt == 0) {
                            NoCommAmt = PokerTranCentreRequestResult.ReqNoCommAmt ?? 0;
                        }

                        if (FactChipAmt != 0 && FactChipAmt != PokerTranCentreRequestResult.ChipAmt.Value) {
                            FactChipAmt = _FactChipAmt;  //保留改過的數
                        } else {
                            _FactChipAmt = PokerTranCentreRequestResult.ChipAmt.Value;
                            RaisePropertyChanged("FactChipAmt");
                        }
                    } else {
                        PokerTranCentreRequestResult = new GetPokerTranCentreRequestByRowIDResult();
                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    }
                } else {
                    PokerTranCentreRequestResult = new GetPokerTranCentreRequestByRowIDResult();
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rpPoker.msg);
                }

                RaisePropertyChanged("FundAmt");
                RaisePropertyChanged("IsFundAmtLTReqAmt");

                GetPokerTranCentreResponse_ByRowIDRt _rt = new GetPokerTranCentreResponse_ByRowIDRt() { pPokerTranCentreRID = PokerTranCentreRequestResult.RowID == null ? 0 : PokerTranCentreRequestResult.RowID.Value };
                GetPokerTranCentreResponse_ByRowIDRp _rp = await _repository.GetPokerTranCentreResponse_ByRowIDAsync(_rt);
                if (_rp.msg == "OK" || _rp.msg == null) {
                    if (_rp.wRecordCount > 0) {
                        PokerTranCentreResponseAllResult = new ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult>(_rp.wLst);
                        PokerTranCentreResponseECHIPResult = new ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult>(_rp.wLst.Where(w => w.RecType == "ECHIP_B"));
                        PokerTranCentreResponseEIOUResult = new ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult>(_rp.wLst.Where(w => w.RecType == "EIOU" && w.TranType.EndsWith("O")));
                        PokerTranCentreResponseHOLDResult = new ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult>(_rp.wLst.Where(w => w.RecType == "HOLD_STORE"));
                    } else {
                        PokerTranCentreResponseAllResult?.Clear();
                        PokerTranCentreResponseECHIPResult?.Clear();
                        PokerTranCentreResponseEIOUResult?.Clear();
                        PokerTranCentreResponseHOLDResult?.Clear();
                    }
                } else {
                    PokerTranCentreResponseAllResult?.Clear();
                    PokerTranCentreResponseECHIPResult?.Clear();
                    PokerTranCentreResponseEIOUResult?.Clear();
                    PokerTranCentreResponseHOLDResult?.Clear();
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void SaveData() {

            //Popup確認 在ParamIn傳入實際出碼的數字
            SysInfo.PopupDtlTitle = IsFoundIn ? Lang.typePOKERCENTRECONFIRM_Core : Lang.txtPokerApproveFoundOut;
            CreatePopup(typeof(View.Popup.PopupPokerCentreConfirmView), ViewModelCode.POKERCENTRCONFIRM,
                new Model.PokerCentreConfirmModel() {
                    wCName = PokerTranCentreRequestResult.AgentCName,
                    wCurrCode = PokerTranCentreRequestResult.CurrCode,
                    wChipAmt = PokerTranCentreRequestResult.ChipAmt,
                    wAgentCodeIn_Display = PokerTranCentreRequestResult.AgentCode_Display
                });
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

        }
        #endregion
    }

}
