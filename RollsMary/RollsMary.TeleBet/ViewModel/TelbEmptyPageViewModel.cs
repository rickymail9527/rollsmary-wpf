using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.TeleBet.Service;

namespace RollsMary.TeleBet.ViewModel {

    public class TelbEmptyPageViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();
        }

        #region private properties
        private ITelebetRepository _repository;
        #endregion private properties

        #region Constructor
        public TelbEmptyPageViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region getters and setters

        #endregion

        #region Command

        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TELBEMPTYPAGE;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Messenger.Default.Register<TelebetDataMessage>(this, OnTelebetDataMessage);
            base.Preload();
        }
        #endregion

        #region private function
        private void OnTelebetDataMessage(TelebetDataMessage pMessage) {
            if (IsFlow) {
                switch (pMessage.FlowCd) {
                    case "Telebet":
                        if (pMessage.TelbNotifyAgent != "EVERY_TIME") {
                            if (pMessage.TelbCreditType == "CHIPB") {
                                Set_FlowPage(new FlowModel() {
                                    bFunctionCd = FunctionCd,
                                    bFlowCd = FlowCd,
                                    bActionType = ActionType.EDIT,
                                    pTelebetRowID = pMessage.TelebetRowID,
                                    pSessionID = pMessage.SessionID,
                                    pTelbSessionID = pMessage.TelbSessionID,
                                }, false, 3);
                            } else {
                                Set_FlowPage(new FlowModel() {
                                    bFunctionCd = FunctionCd,
                                    bFlowCd = FlowCd,
                                    bActionType = ActionType.EDIT,
                                    pTelebetRowID = pMessage.TelebetRowID,
                                    pSessionID = pMessage.SessionID,
                                    pTelbSessionID = pMessage.TelbSessionID,
                                }, false, 4);
                            }
                        }

                        break;
                }
                Messenger.Default.Unregister<TelebetDataMessage>(this, OnTelebetDataMessage);
            }
        }
        #endregion
    }
}
