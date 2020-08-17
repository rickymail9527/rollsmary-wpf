
using Newtonsoft.Json;
using RollsMary.Base.Model;
using RollsMary.Base.View.PopUp;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using GalaSoft.MvvmLight.Command;
using System;
using RollsMary.Base.ViewModel.UserControls.CRMBar;
using RollsMary.Base.ViewModel.Popup;
using CefSharp;

namespace RollsMary.Base.Helpers {
    public class MaryToReactFunction {
        private ViewModelBase __callbackVM;

        public PreferenceProfileModel selectedPreferenceProfile;

        public MaryToReactFunction(ViewModelBase callbackVM) {
            __callbackVM = callbackVM;
        }

        public void CheckActionCode(string pActionType, string pFunctionCd) {
            __callbackVM.Check_ActionCodeProcess(pActionType, new ModelBase() { }, pFunctionCd);
        }

        public void showSuccessMessage() {
            __callbackVM.ShowMessage(DialogType.Information, Lang.global_msgSuccess);
        }

        public void showSaveFailMessage(string errmsg) {
            __callbackVM.ShowMessage(DialogType.Error, Lang.global_msgFail + "," + errmsg);
        }

        public void showFailMessage(string errorMsg) {
            __callbackVM.ShowMessage(DialogType.Error, errorMsg);
        }

        public void popupAgentSummary(string agentCodeIn) {
            __callbackVM.CreatePopup_AgentSummary(agentCodeIn);
        }

        public void popupPreferenceSetting(string preferenceSettingRID, string refTable, string refRID)
        {
            PreferenceTranModel _preferenceTanModel = new PreferenceTranModel
            {
                PreferenceSettingRID = preferenceSettingRID,
                RefTable = refTable,
                RefRID = refRID
            };
            __callbackVM.CreatePopup(typeof(PopupCRMPreferenceProfileSettingView), "PopupCRMPreferenceProfileSettingView", new ModelBase() { bData = _preferenceTanModel });
        }

        public void setCRMBarPreferenceHeight(int height)
        {
            ((UcCRMBarCefAgentPreferenceAndInterestViewModel)__callbackVM).webHeight = height;
        }
        public void setCRMBarPreferencePopupWinHeight(int height)
        {
            ((UcCRMBarCefAgentPreferenceAndInterestViewModel)__callbackVM).webHeight = height + 30;
        }


        public void setSelectedPreferenceProfile(string refRID, string refTable)
        {
            ((UcCRMBarCefAgentPreferenceAndInterestViewModel)__callbackVM).selectedPreferenceProfile = new PreferenceProfileModel()
            {
                RefRID = refRID,
                RefTable = refTable
            }; ;
        }

        public void reloadPreferenceProfile()
        {
            ((PopupCRMPreferenceProfileSettingViewModel)__callbackVM)._winFormsBrowser.ExecuteScriptAsync($"reloadPreferenceProfile('Y')");
        }
        public void reloadNewPreferenceProfile()
        {
            ((PopupCRMPreferenceProfileNewSettingViewModel)__callbackVM)._winFormsBrowser.ExecuteScriptAsync($"reloadPreferenceProfile('Y')");
        }


        public void closePreferencePopup()
        {
            //((PopupCRMPreferenceProfileSettingViewModel)__callbackVM).OnCancelCommand();
            __callbackVM.Run_CloseCommand(PopupResultType.Success);
        }

        public string printConsole(string printMsg)
        {
            return "printConsole:" + printMsg;
        }

        public void closePopup() {
            __callbackVM.Run_CloseCommand();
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

        //this method seem slower
        //public string ModelBaseObject(dynamic param) {
        //    var jsSerializer = new JavaScriptSerializer();
        //    ModelBase test = jsSerializer.ConvertToType<ModelBase>(param);
        //    return "The param type is:" + test.GetType();
        //}

        //this seems better
        public string PassJsonToMary(string json) {
            ModelBase test = JsonConvert.DeserializeObject<ModelBase>(json);
            return "The param type is:" + test.GetType();
        }

        public void EditEAgentMD(string agentCodeIn) {
            __callbackVM.CreatePopup("RollsMary.Marketing.dll", "RollsMary.Marketing.View.MDAgentInfoDtlView", "", new ModelBase { bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.MDAGENTINFODTL, bAgentCodeIn = agentCodeIn }, true, ActionType.EDIT, true, true);

        }

        public void CallCreditPreset(string agentCodeIn, string currCode, string refRID) {
            __callbackVM.CreatePopup("RollsMary.Marker.dll", "RollsMary.Marker.View.CreditDtlPresetView", "CreditDtlPresetView", new ModelBase {
                bAgentCodeIn = agentCodeIn,
                bRowID = 0,
                bActionType = ActionType.INSERT,
                bCurrCode = currCode,
                bRefNo = refRID
            }, true, ActionType.INSERT, true, true);

        }

        public void CallCredit(string agentCodeIn, string currCode, string refRID) {
            __callbackVM.CreatePage("RollsMary.Marker.dll", "RollsMary.Marker.View.CreditDtlView", ViewModelCode.CREDITDTL, new ModelBase() { bAgentCodeIn = agentCodeIn, bFunctionCd = ViewModelCode.CREDITDTL, bCurrCode = currCode, bRefNo = refRID }, ActionType.EDIT);
        }

    }
}
