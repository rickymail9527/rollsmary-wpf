using CRM.Booking.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;


namespace CRM.Booking.Helper {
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

        #region 訂務需求管理打電話
        public void DailToAgent(string pAgentCodeIn, string pTel, string pTelCountryCd) {
            ((ReqBookingManagementViewModel)__callbackVM).DailToAgent(pAgentCodeIn, pTel, pTelCountryCd);
        }
        #endregion
    }
}
