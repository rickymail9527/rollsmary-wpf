using RollsMary.Base.ViewModel;
using RollsMary.CreditControl.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.CreditControl.Helper {
    public class MaryToReactFunction {
        private ViewModelBase __callbackVM;
        private SUNERPCefCreditControlV4ViewModel _v4VM = new SUNERPCefCreditControlV4ViewModel();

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

        public void popPageCommand(string pSource, string pPath) {
            object[] pValue = new object[] { pSource, pPath };
            __callbackVM.Base_Pop_Page(pValue);
        }

        public void onDial(string pAgentCodeIn, string pAuthIdentity) {
            bool rtnResult = false;
            if (pAuthIdentity == "MDBOSS") {
                __callbackVM.ShowMessage(DialogType.Error, Lang.msgErrFail + "\r\n" + Lang.txtMDBoss);
            } else {
                rtnResult = __callbackVM.CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVRView), "ChnageIVRPWD", new RollsMary.Base.Model.ActionByModel() {
                    IVRType = IVRType.CALL_AGENT,
                    pAgentCodeIn = pAgentCodeIn
                });
                if (rtnResult)
                    __callbackVM.Run_CloseCommand(PopupResultType.Success);
            }
        }

        public void AddNewAgentRemarkHis(string agentCodeIn) {
            Base.Model.EditAgentRemarkHisMessage pParam = new Base.Model.EditAgentRemarkHisMessage() { RowId = -1, pActionType = 'I', bActionType = ActionType.INSERT, AgentCodeIn = agentCodeIn };
            __callbackVM.CreatePopup("RollsMary.Agent.dll", "RollsMary.Agent.View.AgentRemarkHisDtlView", "AGENTREMARKHISDTL", pParam, true, pParam.bActionType, true, false);
        }

        public void popupAgentRemark(string agentCodeIn) {
            _v4VM.PopUpAgentRemark(agentCodeIn);
        }


        ////Failed. Seems that the class is too complex?
        //public string RealModelBaseObject(ModelBase param) {
        //    return "The param type is:" + param.GetType();
        //}

        ////Failed. Dont know why
        //public string SimpleObject(CustWinLossSummaryModel param) {
        //    return "The param type is:" + param.GetType();
        //}

        ////this method seem slower
        //public string ModelBaseObject(dynamic param) {
        //    var jsSerializer = new JavaScriptSerializer();
        //    ModelBase test = jsSerializer.ConvertToType<ModelBase>(param);
        //    return "The param type is:" + test.GetType();
        //}

        ////this seems better
        //public string PassJsonToMary(string json) {
        //    ModelBase test = JsonConvert.DeserializeObject<ModelBase>(json);
        //    return "The param type is:" + test.GetType();
        //}

    }
}
