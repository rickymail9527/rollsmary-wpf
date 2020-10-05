using System;
using System.Web.Script.Serialization;
using Newtonsoft.Json;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Others.Helper {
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

        ////Failed. Dont know why
        //public string SimpleObject(CustWinLossSummaryModel param) {
        //    return "The param type is:" + param.GetType();
        //}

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

        public void EditEAgentMD(string agentCodeIn) {
            __callbackVM.CreatePopup("RollsMary.Marketing.dll", "RollsMary.Marketing.View.MDAgentInfoDtlView", "", new ModelBase { bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.MDAGENTINFODTL, bAgentCodeIn = agentCodeIn }, true, ActionType.EDIT, true, true);

        }

        public void CallCreditPreset(string agentCodeIn, string currCode, string refRID, string creditType) {
            __callbackVM.CreatePopup("RollsMary.Marker.dll", "RollsMary.Marker.View.CreditDtlPresetView", "CreditDtlPresetView", new ModelBase {
                bAgentCodeIn = agentCodeIn,
                bRowID = 0,
                bActionType = ActionType.INSERT,
                bCurrCode = currCode,
                bRefNo = refRID,
                bMsg = creditType
            }, true, ActionType.INSERT, true, true);

        }

        public void CallCredit(string agentCodeIn, string currCode, string refRID, string subRecType, dynamic mainType, string actionCode) {
            __callbackVM.CreatePage("RollsMary.Marker.dll", "RollsMary.Marker.View.CreditDtlView", ViewModelCode.CREDITDTL, new ModelBase() { bAgentCodeIn = agentCodeIn, bFunctionCd = ViewModelCode.SUNERP_APPROVAL, bCurrCode = currCode, bRefNo = refRID, bMsg = subRecType, bType = actionCode, bCreditMainType = mainType }, ActionType.EDIT);
        }

        public void CallCreditRollBack(string agentCodeIn, string currCode, string refRID, string creditType, string actionType) {
            __callbackVM.CreatePage("RollsMary.Marker.dll", "RollsMary.Marker.View.CreditDtlView", ViewModelCode.CREDITDTL, new ModelBase() { bAgentCodeIn = agentCodeIn, bFunctionCd = ViewModelCode.SUNERP_APPROVAL, bCurrCode = currCode, bRefNo = refRID, bMsg = creditType, bType = actionType }, ActionType.EDIT);
        }

        public void CallSettleItem(string agentAppRID, string actionCode) {
            var convertRID = Convert.ToInt64(agentAppRID);
            SettleItemSetFilterModel specCommRID = new SettleItemSetFilterModel { SpecificCommissionApplicationRID = convertRID };
            __callbackVM.CreatePopup("RollsMary.Settlement.dll", "RollsMary.Settlement.View.SettleItemSetLstView", "SettleItemSetLstView", new ModelBase() { bFunctionCd = ViewModelCode.SUNERP_APPROVAL, bData = specCommRID, bType = actionCode }, true, ActionType.INSERT, true, true);
        }

        public void CallFinancialCentre(string agentAppRID, string agentCodeIn, string mainType, string quantity) {
            var displayType = mainType == "REDUCE" ? FinancialDisplayType.CAPITAL_WITHDRAWAL : FinancialDisplayType.CHIP_B_WITHDRAWAL;
            var quantityNum = decimal.Parse(quantity);
            __callbackVM.CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FinancialCentreView", new FinancialCentreModel() { pDisplayType = displayType, bFunctionCd = ViewModelCode.SUNERP_APPROVAL, bAgentCodeIn = agentCodeIn, bRefNo = agentAppRID, bType = mainType, wAmount = quantityNum }, true, ActionType.INSERT, true, true);
        }
    }
}