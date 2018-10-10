using RollsMary.Base.ViewModel;
using RollsMary.Share.Models;

namespace RollsMary.Place.Helper {
    class ReactToMaryFunction {
        private ViewModelBase __callbackVM;

        public ReactToMaryFunction(ViewModelBase callbackVM) {
            __callbackVM = callbackVM;
        }

        public void CheckActionCode(string pActionType, string pFunctionCd) {
            __callbackVM.Check_ActionCodeProcess(pActionType, new ModelBase() { }, pFunctionCd); ;
        }
    }
}