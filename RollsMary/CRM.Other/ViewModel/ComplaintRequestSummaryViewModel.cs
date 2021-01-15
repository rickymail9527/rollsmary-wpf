using CefSharp;
using CefSharp.WinForms;
using CRM.Other.Helper;
using Newtonsoft.Json;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows;
using System.Windows.Forms.Integration;

namespace CRM.Other.ViewModel {
    //2019-07-15 [CRM]投訴意見需求
    public class ComplaintRequestSummaryViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            _winFormsBrowser.Dispose();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ComplaintRequestSummaryViewModel>(TypeKey);
        }

        private string __sunerp_url_item_code = "SUNERP_CLIENT_URL";
        private string __function_url = "CRM/ComplaintRequest";

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.COMPLAINTREQUESTSUMMARY;
            TitleName = Lang.typeCOMPLAINTREQUESTSUMMARY_Core;
            base.Set_ViewModel();
        }

        public void Unloaded() {
            _winFormsBrowser.Dispose();
            _winFormsBrowser = null;
        }
        private ChromiumWebBrowser _winFormsBrowser;
        public WindowsFormsHost ComplaintRequestSummaryWindowsFormsHost {
            get {
                if (SysInfo.IsDownTimeMode) {
                    __sunerp_url_item_code = "SUNERP_CLIENT_DOWNTIME_URL";
                }

                var sysMode = SysInfo.mSysTable.Where(w => w.wItemCode == __sunerp_url_item_code && w.wType == "SYS").FirstOrDefault();
                if (sysMode == null || string.IsNullOrWhiteSpace(sysMode.wValue)) {
                    ShowMessage(DialogType.Warning, Lang.msgNotSetClientURL);
                    return null;
                }
                _winFormsBrowser = new ChromiumWebBrowser(sysMode.wValue + (sysMode.wValue.EndsWith("/") ? "" : "/") + __function_url);
                _winFormsBrowser.JavascriptObjectRepository.Register("MaryVM", new MaryToReactFunction(this), true);
                _winFormsBrowser.MenuHandler = new MenuHandler();
                _winFormsBrowser.FrameLoadEnd += _winFormBrowser_FrameLoadEnd;
                return new WindowsFormsHost() { Child = _winFormsBrowser };
            }
        }

        public override void Preload() {
            base.Preload();
        }

        private void _winFormBrowser_FrameLoadEnd(object e, FrameLoadEndEventArgs eventArgs) {
            var COMPLAINTREQUESTSUMMARY = LoginInfo.RoleFunctionList.Where(x => x.wFunctionCd == "COMPLAINTREQUESTSUMMARY").ToList();
            ExecuteReactFunction($"app2maryBridge.getFunctionList('{JsonConvert.SerializeObject(COMPLAINTREQUESTSUMMARY)}')");
            ExecuteReactFunction($"setLoginInfo('{SerializeLoginInfo.ToJson()}')");
        }

        //Execute js function from react
        private void ExecuteReactFunction(string functionName) {
            try {
                _winFormsBrowser.ExecuteScriptAsync(functionName);

            } catch (Exception e) {
                MessageBox.Show("Error while executing Javascript: " + e.Message, "Error", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }
        public override void Run_SaveCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('SAVE','{this.FunctionCd}','{base.UpdateUserRid}')");
            base.Run_SaveCommand();
        }

        public override void Run_SearchCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('SEARCH','COMPLAINTREQUESTSUMMARY','{base.UpdateUserRid}')");
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('RESET','COMPLAINTREQUESTSUMMARY','{base.UpdateUserRid}')");
            base.Run_ResetCommand();
        }



        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('{pActionType}','{pFunctionCd}','{base.UpdateUserRid}')");
        }


    }
}
