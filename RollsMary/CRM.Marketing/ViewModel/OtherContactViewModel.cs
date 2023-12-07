using CefSharp;
using CefSharp.WinForms;
using CRM.Marketing.Helper;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows;
using System.Windows.Forms.Integration;

namespace CRM.Marketing.ViewModel {
    // OP#35361, [CRM] 其他部門接觸
    public class OtherContactViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            _winFormsBrowser.Dispose();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OtherContactViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SUNERP_OTHERCONTACT;
            TitleName = Lang.typeSUNERP_OTHERCONTACT_Core;
            base.Set_ViewModel();
        }

        public void Unloaded() {
            _winFormsBrowser.Dispose();
            _winFormsBrowser = null;
        }
        private ChromiumWebBrowser _winFormsBrowser;
        public WindowsFormsHost OtherContactWindowsFormsHost {
            get {
                var sysMode = RollsMary.Share.Global.SysInfo.mSysTable.Where(w => w.wItemCode == "SUNERP_CLIENT_URL" && w.wType == "SYS").FirstOrDefault();
                if (sysMode == null || string.IsNullOrWhiteSpace(sysMode.wValue)) {
                    ShowMessage(DialogType.Warning, Lang.msgNotSetClientURL);
                    return null;
                }
                _winFormsBrowser = new ChromiumWebBrowser(sysMode.wValue + (sysMode.wValue.EndsWith("/") ? "" : "/") + "OtherContact");
                _winFormsBrowser.JavascriptObjectRepository.Register("MaryVM", new MaryToReactFunction(this), true);
                _winFormsBrowser.MenuHandler = new MenuHandler();
                _winFormsBrowser.FrameLoadEnd += _winFormBrowser_FrameLoadEnd;
                return new WindowsFormsHost() { Child = _winFormsBrowser };
            }
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.SearchCommand, false);
            base.Preload();
        }

        private void _winFormBrowser_FrameLoadEnd(object e, FrameLoadEndEventArgs eventArgs) {
            if (eventArgs.Frame.IsMain) {
                //var SUNERP_OTHERCONTACT = LoginInfo.RoleFunctionList.Where(x => x.wFunctionCd == "SUNERP_OTHERCONTACT").ToList();
                //ExecuteReactFunction($"app2maryBridge.getFunctionList('{JsonConvert.SerializeObject(SUNERP_OTHERCONTACT)}')");
                ExecuteReactFunction($"setLoginInfo('{SerializeLoginInfo.ToJson()}')");
            }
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
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('SEARCH','SUNERP_OTHERCONTACT','{base.UpdateUserRid}')");
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('RESET','SUNERP_OTHERCONTACT','{base.UpdateUserRid}')");
            base.Run_ResetCommand();
        }



        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('{pActionType}','{pFunctionCd}','{base.UpdateUserRid}')");
        }


    }
}
