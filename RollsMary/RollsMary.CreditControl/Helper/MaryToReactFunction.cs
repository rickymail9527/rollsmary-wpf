using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.CreditControl.Helper {
    public class MaryToReactFunction {
        private ViewModelBase __callbackVM;

        public MaryToReactFunction(ViewModelBase callbackVM) {
            __callbackVM = callbackVM;
        }

        public void CheckActionCode(string pActionType, string pFunctionCd) {
            __callbackVM.Check_ActionCodeProcess(pActionType, new ModelBase() { }, pFunctionCd);
        }

        public void showSuccessMessage() {
            GalaSoft.MvvmLight.Threading.DispatcherHelper.UIDispatcher.Invoke(() => {
                __callbackVM.ShowMessage(Share.Global.Constants.DialogType.Information, Lang.global_msgSuccess);
            });
        }

        public void showSaveFailMessage(string errmsg) {
            GalaSoft.MvvmLight.Threading.DispatcherHelper.UIDispatcher.Invoke(() => {
                __callbackVM.ShowMessage(Share.Global.Constants.DialogType.Error, Lang.global_msgFail + "," + errmsg);
            });
        }

        public void showErrorMessage(string errmsg) {
            GalaSoft.MvvmLight.Threading.DispatcherHelper.UIDispatcher.Invoke(() => {
                __callbackVM.ShowMessage(Share.Global.Constants.DialogType.Error, errmsg);
            });
        }

        public void showFailMessage(string errmsg) {
            __callbackVM.ShowMessage(Share.Global.Constants.DialogType.Error, errmsg);
        }

        public void EditEAgentMD(string agentCodeIn) {
            __callbackVM.CreatePage("RollsMary.Marketing.dll", "RollsMary.Marketing.View.MDAgentInfoDtlView", ViewModelCode.MDAGENTINFODTL, new ModelBase() { bAgentCodeIn = agentCodeIn });
        }

        //public void PassObjectToMary(object test) {
        //    var t = test;

        //}

        //public string ComplexParamObject(object param) {
        //    if (param == null) {
        //        return "param is null";
        //    }
        //    param = (ModelBase)param;
        //    return "The param type is:" + param.GetType();
        //}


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
