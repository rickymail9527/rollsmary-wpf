using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;

namespace RollsMary.Poker.ViewModel.Popup {
    public class PopupPokerPlayerDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }
            if (DateTimePeriodVM != null)
                DateTimePeriodVM.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupPokerAgentAddCapitalViewModel>(TypeKey);

        }

        #region private properties
        private PokerRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupPokerPlayerDtlViewModel() {
            __repositoryDb = new PokerRepository();

        }
        #endregion

        #region properties
        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentCodeVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentCodeVM.IncludeTerminate = "I";
                }
                return _UcAgentCodeVM;
            }
        }
        private UcDateTimePeriodViewModel _DateTimePeriodVM;
        public UcDateTimePeriodViewModel DateTimePeriodVM {
            get {
                if (_DateTimePeriodVM == null) {
                    _DateTimePeriodVM = new UcDateTimePeriodViewModel();
                }
                return _DateTimePeriodVM;
            }
        }
        private DataList<GetPokerTranAgentLstResult> __PokerTranAgentLst;

        public DataList<GetPokerTranAgentLstResult> PokerTranAgentLst {
            get {
                if (__PokerTranAgentLst == null) {
                    __PokerTranAgentLst = new DataList<GetPokerTranAgentLstResult>();
                }

                return __PokerTranAgentLst;
            }
        }

        private string __wPokerPlayerStatus;
        public string wPokerPlayerStatus {
            get {

                return __wPokerPlayerStatus = "Y";
            }
            set {
                Set(() => wPokerPlayerStatus, ref __wPokerPlayerStatus, value);
            }
        }

        private int __wPokerAddedCapitalAmt;
        public int wPokerAddedCapitalAmt {
            get {

                return __wPokerAddedCapitalAmt;
            }
            set {
                Set(() => wPokerAddedCapitalAmt, ref __wPokerAddedCapitalAmt, value);
            }
        }

        private string __wPokerTeamAgent_Commission;
        public string wPokerTeamAgent_Commission {
            get {

                return __wPokerTeamAgent_Commission = "2%";
            }
            set {
                Set(() => wPokerTeamAgent_Commission, ref __wPokerTeamAgent_Commission, value);
            }
        }

        private string __wPokerCompany_Commission;
        public string wPokerCompany_Commission {
            get {

                return __wPokerCompany_Commission = "1%";
            }
            set {
                Set(() => wPokerCompany_Commission, ref __wPokerCompany_Commission, value);
            }
        }


        #endregion

        #region command
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPPOKERPLAYERDTL;
            ModuleTitle = Lang.typePOKERPLAYERDTL_core;
            this.TitleName = Lang.typePOKERPLAYERDTL_core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn)) {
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
                DateTimePeriodVM.wFmDate = System.DateTime.UtcNow.AddHours(8);
                GetPokerTranAgentLstRp _rp = await __repositoryDb.GetPokerTranAgentLst(new GetPokerTranAgentLstRt() {
                    pPokerTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID
                });

                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        UcAgentCodeVM.wAgentCodeIn = _rp.wLst[0].AgentCodeIn;
                        DateTimePeriodVM.wFmDateTime = _rp.wLst[0].StartDT;
                        DateTimePeriodVM.wToDateTime = _rp.wLst[0].EndDT;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }


            } catch (Exception) {

                throw;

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
