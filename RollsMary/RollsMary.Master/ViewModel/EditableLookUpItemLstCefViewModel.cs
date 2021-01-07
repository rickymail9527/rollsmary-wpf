using System;
using System.Linq;
using System.Windows;
using System.Windows.Forms.Integration;
using CefSharp;
using RollsMary.Base.ViewModel;
using RollsMary.Master.Helpers;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;

namespace RollsMary.Master.ViewModel {
    public class EditableLookUpItemLstCefViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            _winFormsBrowser.Dispose();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<EditableLookUpItemLstCefViewModel>(TypeKey);
        }
        private string _function_url = "LookUpItem";
        private string recTypes;
        private CefSharp.WinForms.ChromiumWebBrowser _winFormsBrowser;

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.EDITABLELOOKUPITEM;
            base.Set_ViewModel();
        }

        public WindowsFormsHost MyWindowsFormsHost {
            get {
                var sysMode = Share.Global.SysInfo.mSysTable.Where(w => w.wItemCode == "SUNERP_CLIENT_URL" && w.wType == "SYS").FirstOrDefault();
                if (sysMode == null || string.IsNullOrWhiteSpace(sysMode.wValue)) {
                    return null;
                }
                if (_winFormsBrowser == null) {
                    _winFormsBrowser = new CefSharp.WinForms.ChromiumWebBrowser(sysMode.wValue + (sysMode.wValue.EndsWith("/") ? "" : "/") + _function_url);
                    _winFormsBrowser.JavascriptObjectRepository.Register("MaryVM", new MaryToReactFunction(this), true);
                    _winFormsBrowser.MenuHandler = new MenuHandler();
                    _winFormsBrowser.DownloadHandler = new DownloadHandler();
                    _winFormsBrowser.FrameLoadEnd += (sender, args) => {
                        if (args.Frame.IsMain) {
                            _winFormsBrowser.ExecuteScriptAsync($"setLoginInfo('{SerializeLoginInfo.ToJson()}')");
                            _winFormsBrowser.ExecuteScriptAsync($"setLookUpItemRecType('{ParamIn.bType}')");
                        }
                    };
                }

                return new WindowsFormsHost() { Child = _winFormsBrowser };
            }
        }

        public CefSharp.WinForms.ChromiumWebBrowser WinFormsBrowser {
            get {
                return _winFormsBrowser;
            }
            set { Set(() => WinFormsBrowser, ref _winFormsBrowser, value); }
        }

        public override void Preload() {
            //string _itemCode = "Pit_CLIENT_URL";
            //string _foreign = !new string[] { "philippines", "vietnam", "cambodia" }.Contains(LoginInfo.wLocation) ? "" : "_FOREIGN";
            //var sysMode = Share.Global.SysInfo.mSysTable.Where(w => w.wItemCode == ("Pit_CLIENT_URL" + _foreign) && w.wType == "SYS").FirstOrDefault();
            //WinFormsBrowser.Load(sysMode.wValue + (sysMode.wValue.EndsWith("/") ? "" : "/") + "MarketingV3");
            //WinFormsBrowser.Load("http://localhost:3000/MarketingV3");
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);

            //base.Set_ViewModel();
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
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('UPDATE','{this.FunctionCd}','{UpdateUserRid}','{UpdateAuthRid}')");
            base.Run_SaveCommand();
        }
        public override void Run_AddCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('INSERT','{this.FunctionCd}','{UpdateUserRid}','{UpdateAuthRid}')");
            base.Run_AddCommand();
        }

        public override void Run_PreviewCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('PREVIEW','{this.FunctionCd}','{UpdateUserRid}','{UpdateAuthRid}')");
            base.Run_PreviewCommand();
        }

        public override void Run_PrintCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('PRINT','{this.FunctionCd}','{UpdateUserRid}','{UpdateAuthRid}')");
            base.Run_PrintCommand();
        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View            
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('{pActionType}','{pFunctionCd}','{UpdateUserRid}','{UpdateAuthRid}')");
        }
    }

}
