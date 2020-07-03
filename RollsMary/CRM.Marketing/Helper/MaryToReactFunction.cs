using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;


namespace CRM.Marketing.Helper {
    public class MaryToReactFunction {
        private ViewModelBase __callbackVM;

        public MaryToReactFunction(ViewModelBase callbackVM) {
            __callbackVM = callbackVM;
        }

        public void CheckActionCode(string pActionType, string pFunctionCd) {
            __callbackVM.Check_ActionCodeProcess(pActionType, new ModelBase() { }, pFunctionCd);
        }

        public void showSuccessMessage() {
            __callbackVM.ShowMessage(DialogType.Information, Lang.global_msgSuccess);
        }

        public void showSaveFailMessage() {
            __callbackVM.ShowMessage(DialogType.Error, Lang.global_msgFail);
        }

        public void showFailMessage(string errorMsg) {
            __callbackVM.ShowMessage(DialogType.Error, errorMsg);
        }

        public void popupAgentSummary(string agentCodeIn) {
            __callbackVM.CreatePopup_AgentSummary(agentCodeIn);
        }
    }
}
