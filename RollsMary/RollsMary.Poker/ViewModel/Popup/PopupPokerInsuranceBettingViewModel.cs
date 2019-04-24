using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Linq;

namespace RollsMary.Poker.ViewModel.Popup {
    public class PopupPokerInsuranceBettingViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupPokerInsuranceBettingViewModel>(TypeKey);
        }

        #region private properties
        private PokerRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupPokerInsuranceBettingViewModel() {
            __repositoryDb = new PokerRepository();

        }
        #endregion

        #region properties
        private GetPokerInsuranceTranDtlResult __PokerInsuranceTranDtlResult;
        public GetPokerInsuranceTranDtlResult PokerInsuranceTranDtlResult { get { return __PokerInsuranceTranDtlResult; } set { Set(() => PokerInsuranceTranDtlResult, ref __PokerInsuranceTranDtlResult, value); } }

        private DataList<GenPokerInsuranceRatioResult> __PokerInsuranceRatioLst;

        public DataList<GenPokerInsuranceRatioResult> PokerInsuranceRatioLst {
            get {
                if (__PokerInsuranceRatioLst == null) {
                    __PokerInsuranceRatioLst = new DataList<GenPokerInsuranceRatioResult>();
                }

                return __PokerInsuranceRatioLst;
            }
        }


        private bool __IsCheckOnBet;
        public bool IsCheckOnbet {
            get {

                return __IsCheckOnBet;
            }
            set {
                Set(() => IsCheckOnbet, ref __IsCheckOnBet, value);
                RaisePropertyChanged("wInsuranceAmt");
            }
        }

        public decimal wInsuranceAmt {
            get { return (PokerInsuranceTranDtlResult != null) ? (IsCheckOnbet == true ? PokerInsuranceTranDtlResult.Amount * PokerInsuranceTranDtlResult.InsuranceRate * (-1) : PokerInsuranceTranDtlResult.Amount) : 0; }
            set {
                PokerInsuranceTranDtlResult.InsuranceAmt = value;
            }
        }

        #endregion

        #region command
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPPOKERINSURANCEBETTING;
            ModuleTitle = Lang.typePOKERINSURANCEBETTING_Core;
            this.TitleName = Lang.typePOKERINSURANCEBETTING_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(PokerInsuranceTranDtlResult.AgentCodeDisplay) || string.IsNullOrEmpty(PokerInsuranceTranDtlResult.AgentCodeDisplay) || string.IsNullOrEmpty(PokerInsuranceTranDtlResult.Amount.ToString()) || string.IsNullOrEmpty(PokerInsuranceTranDtlResult.InsuranceRate.ToString())) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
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
                GetPokerInsuranceTranDtlRp _rp = await __repositoryDb.GetPokerInsuranceTranDtl(new GetPokerInsuranceTranDtlRt {
                    pPokerInsTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID,
                    pPokerInsTranDtlRID = (ParamIn == null) ? -1 : ParamIn.bRowID,
                    pRecStatus = "A"
                });
                GenPokerInsuranceRatioLstRp _rp2 = await __repositoryDb.GenPokerInsuranceRatioLst(new GenPokerInsuranceRatioLstRt() {
                    pPokerTranRid = (ParamIn == null) ? -1 : ParamIn.bRowID
                });

                if (_rp.msg == "OK" && _rp2.msg == "OK") {
                    PokerInsuranceTranDtlResult = _rp.wResult;
                    __PokerInsuranceRatioLst = new DataList<GenPokerInsuranceRatioResult>(_rp2.wLst.Where(w => !string.IsNullOrWhiteSpace(w.AgentCodeIn)).ToList());
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            try {
                IsBusy = true;

            } finally {
                IsBusy = false;
            }
        }
        #endregion

    }
}
