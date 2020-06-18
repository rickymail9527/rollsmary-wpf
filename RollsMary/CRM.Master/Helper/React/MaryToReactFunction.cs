using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace CRM.Master.Helper.React {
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

        public void showFailMessage(string errmsg) {
            __callbackVM.ShowMessage(DialogType.Error, Lang.global_msgFail + "," + errmsg);
        }
    }
}
