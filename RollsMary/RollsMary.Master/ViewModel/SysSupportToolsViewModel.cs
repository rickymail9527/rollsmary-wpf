using CefSharp;
using RollsMary.Base.ViewModel;
using RollsMary.Master.Helpers;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows;
using System.Windows.Forms.Integration;

namespace RollsMary.Master.ViewModel {
    public class SysSupportToolsViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            _winFormsBrowser.Dispose();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SysSupportToolsViewModel>(TypeKey);
        }


        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SYSSUPPORTTOOLS;
            TitleName = Lang.typeSYSSUPPORTTOOLS_Core;
            base.Set_ViewModel();
        }

        public WindowsFormsHost SysSupportToolsWindowsFormsHost {
            get {
                var sysMode = Share.Global.SysInfo.mSysTable.Where(w => w.wItemCode == "SUNERP_CLIENT_URL" && w.wType == "SYS").FirstOrDefault();
                if (sysMode == null || string.IsNullOrWhiteSpace(sysMode.wValue)) {
                    ShowMessage(DialogType.Warning, Lang.msgNotSetClientURL);
                    return null;
                }
                _winFormsBrowser = new CefSharp.WinForms.ChromiumWebBrowser(sysMode.wValue + (sysMode.wValue.EndsWith("/") ? "" : "/") + "SupportTools");
                _winFormsBrowser.JavascriptObjectRepository.Register("MaryVM", new MaryToReactFunction(this), true);
                _winFormsBrowser.MenuHandler = new MenuHandler();
                return new WindowsFormsHost() { Child = _winFormsBrowser };

            }
        }

        private CefSharp.WinForms.ChromiumWebBrowser _winFormsBrowser;


        public override void Preload() {
            base.Preload();
        }

        //Execute js function from React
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

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('{pActionType}','{pFunctionCd}','{base.UpdateUserRid}')");

        }


    }
}
