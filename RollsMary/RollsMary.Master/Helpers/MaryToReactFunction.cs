using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;


namespace RollsMary.Master.Helpers {
    public class MaryToReactFunction {
        private ViewModelBase __callbackVM;

        public MaryToReactFunction(ViewModelBase callbackVM) {
            __callbackVM = callbackVM;
        }

        public void CheckActionCode(string pActionType, string pFunctionCd) {
            __callbackVM.Check_ActionCodeProcess(pActionType, new ModelBase() { }, pFunctionCd);
        }

        public void showSuccessMessage() {
            __callbackVM.ShowMessage(Share.Global.Constants.DialogType.Information, Lang.global_msgSuccess);
        }

        public void showSaveFailMessage(string errmsg) {
            __callbackVM.ShowMessage(Share.Global.Constants.DialogType.Error, Lang.global_msgFail + "," + errmsg);
        }

        public void showFailMessage(string errorMsg)
        {
            __callbackVM.ShowMessage(DialogType.Error, errorMsg);
        }

    }
}
