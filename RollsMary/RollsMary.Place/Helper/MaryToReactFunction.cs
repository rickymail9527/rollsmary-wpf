using Newtonsoft.Json;
using RollsMary.Base.ViewModel;
using RollsMary.Place.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Web.Script.Serialization;

namespace RollsMary.Place.Helper {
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

        public void popPageCommand(string pSource, string pPath) {
            object[] pValue = new object[] { pSource, pPath };
            __callbackVM.Base_Pop_Page(pValue);
        }

        //public void PassObjectToMary(object test) {
        //    var t = test;

        //}

        public string ComplexParamObject(object param) {
            if (param == null) {
                return "param is null";
            }
            param = (ModelBase)param;
            return "The param type is:" + param.GetType();
        }


        //Failed. Seems that the class is too complex?
        public string RealModelBaseObject(ModelBase param) {
            return "The param type is:" + param.GetType();
        }

        //Failed. Dont know why
        public string SimpleObject(CustWinLossSummaryModel param) {
            return "The param type is:" + param.GetType();
        }

        //this method seem slower
        public string ModelBaseObject(dynamic param) {
            var jsSerializer = new JavaScriptSerializer();
            ModelBase test = jsSerializer.ConvertToType<ModelBase>(param);
            return "The param type is:" + test.GetType();
        }

        //this seems better
        public string PassJsonToMary(string json) {
            ModelBase test = JsonConvert.DeserializeObject<ModelBase>(json);
            return "The param type is:" + test.GetType();
        }

    }
}