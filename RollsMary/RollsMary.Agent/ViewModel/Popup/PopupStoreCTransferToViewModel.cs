using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;


namespace RollsMary.Agent.ViewModel.Popup {
    public class PopupStoreCTransferToViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupStoreCTransferToViewModel>(TypeKey);
        }

        #region private properties
        private IAgentRepository _repository;
        #endregion

        #region Constructor
        public PopupStoreCTransferToViewModel(IAgentRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private GetAgentCompanyStoreCardResult _AgentCompanyStoreCardResult;
        public GetAgentCompanyStoreCardResult AgentCompanyStoreCardResult {
            get { return _AgentCompanyStoreCardResult; }
            set { Set(() => AgentCompanyStoreCardResult, ref _AgentCompanyStoreCardResult, value); }
        }

        private UcAmountViewModel __UcAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (__UcAmountVM == null) {
                    __UcAmountVM = new UcAmountViewModel() { };
                }
                return __UcAmountVM;
            }
        }

        private List<CageOption> __CageList;
        public List<CageOption> CageList {
            get { return __CageList; }
            set { Set(() => CageList, ref __CageList, value); }
        }


        private string _wCageCodeIn;
        public string wCageCodeIn {
            get { return _wCageCodeIn; }
            set { Set(() => wCageCodeIn, ref _wCageCodeIn, value); }
        }

        private string _wRemark;
        public string wRemark {
            get { return _wRemark; }
            set { Set(() => wRemark, ref _wRemark, value); }
        }

        private string _wStoreCFrom;
        public string wStoreCFrom {
            get { return _wStoreCFrom; }
            set { Set(() => wStoreCFrom, ref _wStoreCFrom, value); }
        }

        private string _wStoreCTo;
        public string wStoreCTo {
            get { return _wStoreCTo; }
            set { Set(() => wStoreCTo, ref _wStoreCTo, value); }
        }

        private GetAgentSummaryResult AgentSummaryResult;
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPSTORECTRANSFERTO;
            ModuleTitle = Lang.typePOPUPSTORECTRANSFERTO_Core;
            //SetDtlTitleName(Lang.typePOPUPSTORECTRANSFERTO_Core);
            TitleName = Lang.typePOPUPSTORECTRANSFERTO_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            GenTransferGuid();
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (UcAmountVM.wAmount == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrCannotBeZero);
                return false;
            } else if (AgentCompanyStoreCardResult != null && AgentSummaryResult != null && AgentCompanyStoreCardResult.wAgentCodeIn == AgentSummaryResult.wAgentCodeIn) {
                if (LoginInfo.wCageCodeIn == wCageCodeIn) {
                    ShowMessage(DialogType.Caution, Lang.global_msgInfoSameAgent);
                    return false;
                }
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #endregion

        #region private function
        private async void LoadData() {
            try {
                IsBusy = true;
                AgentSummaryResult = ParamIn.bData as GetAgentSummaryResult;
                if (AgentSummaryResult != null) {
                    wStoreCTo = AgentSummaryResult.wAgentCode;
                    CageList = Share.Global.OptionLst.CageLst.Options.Where(s => s.wCompNo == AgentSummaryResult.wCompNo).ToList();
                    if (CageList.Count > 0) {
                        wCageCodeIn = CageList[0].wCageCodeIn;
                    } else {
                        wCageCodeIn = AgentSummaryResult.wCageCodeIn;
                    }
                }
                GetAgentCompanyStoreCardRt _rt = new GetAgentCompanyStoreCardRt();
                _rt.pCompNo = LoginInfo.wCompNo;
                _rt.pType = "STOREC";
                _rt.pCageCodeIn = LoginInfo.wCageCodeIn;
                GetAgentCompanyStoreCardRp _c = await _repository.GetAgentCompanyStoreCard(_rt);
                if (_c.msg == "OK") {
                    if (_c.wLst.Length > 0) {
                        AgentCompanyStoreCardResult = _c.wLst.FirstOrDefault();
                        wStoreCFrom = AgentCompanyStoreCardResult.wAgentCode;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
            } catch (Exception) {

                throw;

            } finally {
                IsBusy = false;
            }
        }

        private void SaveData() {
            TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
            pTCM.pGUID = TransferGuid;

            TransferModel pTM = new TransferModel();
            //pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
            pTM.wDepositor = AgentSummaryResult.wCName;
            pTM.wFuncCd = FunctionCd;
            pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();
            pTM.wSearchOverSea = 'N';

            int _tmpDtlCount = 1;

            pTM.TransferDtl.Add(new TransferModelDtl() {
                TranID = 1,
                DtlID = _tmpDtlCount,
                wTranSeq = _tmpDtlCount,
                wTransferTranType = TransferTranType.FROM,
                wTransferType = TransferType.CHIP,
                RowID = 0,
                wAgentCodeIn = AgentCompanyStoreCardResult.wAgentCodeIn,
                wType = "B",
                wCompNo = AgentSummaryResult.wCompNo,
                wCageCodeIn = wCageCodeIn,//AgentSummaryResult.wCageCodeIn,
                wCounter = "1",
                wAmount = UcAmountVM.wAmount,
                wCurrCode = UcAmountVM.wCurrCode,
                wFxRate = 1,
                wFxRateToHKD = UcAmountVM.wFxRate,
                wRefNo = "",
                wRemark = wRemark,
                wSysRemark = wRemark,
                ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" },
                wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
            });

            _tmpDtlCount++;

            pTM.TransferDtl.Add(new TransferModelDtl() {
                TranID = 2,
                DtlID = _tmpDtlCount,
                wTranSeq = _tmpDtlCount,
                wTransferTranType = TransferTranType.TO,
                wTransferType = TransferType.CHIP,
                RowID = 0,
                wAgentCodeIn = AgentSummaryResult.wAgentCodeIn,
                wType = "B",
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wCounter = LoginInfo.wCounter,
                wAmount = UcAmountVM.wAmount,
                wCurrCode = UcAmountVM.wCurrCode,
                wFxRate = 1,
                wFxRateToHKD = UcAmountVM.wFxRate,
                wRefNo = "",
                wRemark = wRemark,
                wSysRemark = wRemark,
                ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" },
                wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
            });

            pTCM.pTM = pTM;
            bool _RtnResult = Set_Transfer(ref pTCM, true);

            if (_RtnResult) {
                Run_CloseCommand(true);
            }
        }
        #endregion
    }
}
