using Newtonsoft.Json;
using RollsMary.Base.ViewModel;
using RollsMary.Place.Model;
using RollsMary.Share.Models;
using System.Web.Script.Serialization;

namespace RollsMary.Place.Helper {
    class MaryToReactFunction {
        private ViewModelBase __callbackVM;

        public MaryToReactFunction(ViewModelBase callbackVM) {
            __callbackVM = callbackVM;
        }

        public void CheckActionCode(string pActionType, string pFunctionCd) {
            __callbackVM.Check_ActionCodeProcess(pActionType, new ModelBase() { }, pFunctionCd);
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