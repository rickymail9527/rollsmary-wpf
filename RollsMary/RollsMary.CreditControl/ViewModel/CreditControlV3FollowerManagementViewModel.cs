using CefSharp;
using RollsMary.CreditControl.Helper;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows;
using System.Windows.Forms.Integration;

namespace RollsMary.CreditControl.ViewModel {
    public class CreditControlV3FollowerManagementViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();
            _winFormsBrowser.Dispose();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CreditControlV3FollowerManagementViewModel>(TypeKey);
        }

        private string __sunerp_url_item_code = "SUNERP_CLIENT_URL";
        private string __function_url = "CreditControlV3Master";

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CREDITCONTROLV3FOLLOWERMANAGEMENT;
            ModuleTitle = Lang.typeCREDITCONTROLV3FOLLOWERMANAGEMENT_Core;
            base.TitleName = Lang.typeCREDITCONTROLV3FOLLOWERMANAGEMENT_Core;
            //this.PropertyChanged += VMPropertyChanged;
            base.Set_ViewModel();
        }

        public WindowsFormsHost CreditControlV3FollowerManagementWindowsFormsHost {
            get {
                if (SysInfo.IsDownTimeMode) {
                    __sunerp_url_item_code = "SUNERP_CLIENT_DOWNTIME_URL";
                }

                var sysMode = SysInfo.mSysTable.Where(w => w.wItemCode == __sunerp_url_item_code && w.wType == "SYS").FirstOrDefault();
                if (sysMode == null || string.IsNullOrWhiteSpace(sysMode.wValue)) {
                    ShowMessage(DialogType.Warning, Lang.msgNotSetClientURL);
                    return null;
                }
                _winFormsBrowser = new CefSharp.WinForms.ChromiumWebBrowser(sysMode.wValue + (sysMode.wValue.EndsWith("/") ? "" : "/") + __function_url);
                //_winFormsBrowser = new CefSharp.WinForms.ChromiumWebBrowser(sysMode.wValue + (sysMode.wValue.EndsWith("/") ? "" : "/") + "CreditControlV3");
                _winFormsBrowser.JavascriptObjectRepository.Register("MaryVM", new MaryToReactFunction(this), true);
                _winFormsBrowser.MenuHandler = new MenuHandler();
                _winFormsBrowser.DownloadHandler = new DownloadHandler();

                return new WindowsFormsHost() { Child = _winFormsBrowser };
            }
        }

        private CefSharp.WinForms.ChromiumWebBrowser _winFormsBrowser;
        public override void Preload() {
            base.Preload();
        }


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
        public override void Run_AddCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('INSERT','{this.FunctionCd}')");
            base.Run_AddCommand();
        }

        public override void Run_PreviewCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('PREVIEW','{this.FunctionCd}')");
            base.Run_PreviewCommand();
        }

        public override void Run_PrintCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('PRINT','{this.FunctionCd}')");
            base.Run_PrintCommand();
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('{pActionType}','{pFunctionCd}','{base.UpdateUserRid}')");

        }


    }
}
