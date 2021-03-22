using System;
using System.Linq;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Windows;
using System.Windows.Forms.Integration;
using RollsMary.Base.Model;
using RollsMary.Marketing.Helpers;
using CefSharp;
using RollsMary.Share.Models;

namespace RollsMary.Marketing.ViewModel {
    public class PreferenceProfileViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            _winFormsBrowser.Dispose();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PreferenceProfileViewModel>(TypeKey);
        }

        private string __sunerp_url_item_code = "SUNERP_CLIENT_URL";
        private string __function_url = "PreferenceProfile";

        private PreferenceProfileFilterModel _filter = new PreferenceProfileFilterModel();

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SUNERP_PREFERENCEPROFILE;
            ModuleTitle = Lang.typeSUNERP_PREFERENCEPROFILE_CORE;
            TitleName = Lang.typeSUNERP_PREFERENCEPROFILE_CORE;
            //this.PropertyChanged += VMPropertyChanged;
            base.Set_ViewModel();
        }


        public WindowsFormsHost MyWindowsFormsHost {
            get {

                var sysMode = Share.Global.SysInfo.mSysTable.Where(w => w.wItemCode == (__sunerp_url_item_code) && w.wType == "SYS").FirstOrDefault();
                if (sysMode == null || string.IsNullOrWhiteSpace(sysMode.wValue)) {
                    // ShowMessage(DialogType.Warning, Lang.msgNotSetClientURL);
                    return null;
                }
                if (_winFormsBrowser == null) {
                    _winFormsBrowser = new CefSharp.WinForms.ChromiumWebBrowser(sysMode.wValue + (sysMode.wValue.EndsWith("/") ? "" : "/") + __function_url);
                    //_winFormsBrowser = new CefSharp.WinForms.ChromiumWebBrowser("http://localhost:3000/" + __function_url);
                    _winFormsBrowser.JavascriptObjectRepository.Register("MaryVM", new MaryToReactFunction(this), true);
                    _winFormsBrowser.MenuHandler = new MenuHandler();
                    _winFormsBrowser.DownloadHandler = new DownloadHandler();
                    _winFormsBrowser.FrameLoadEnd += (sender, args) => {
                        if (args.Frame.IsMain) {
                            _winFormsBrowser.ExecuteScriptAsync($"setLoginInfo('{SerializeLoginInfo.ToJson()}')");
                            _winFormsBrowser.ExecuteScriptAsync($"setPreferenceProfileFilterInfo('{SerializeFilterInfo.ToJson(_filter)}')");
                        }
                    };
                }

                return new WindowsFormsHost() { Child = _winFormsBrowser };
            }
        }

        private CefSharp.WinForms.ChromiumWebBrowser _winFormsBrowser;

        public CefSharp.WinForms.ChromiumWebBrowser WinFormsBrowser {
            get {
                return _winFormsBrowser;
            }
        }

        public override void Preload() {
            if (ParamIn?.bData != null) {
                _filter = (PreferenceProfileFilterModel)ParamIn.bData;
            } else {
                _filter = new PreferenceProfileFilterModel();
            }
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.SearchCommand, false);
            RegisterMessage();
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

        private void RegisterMessage() {
            //Messenger.Default.Unregister<UpdateCountMessage>(this, OnUpdateCountMessage);

            //Messenger.Default.Register<UpdateCountMessage>(this, OnUpdateCountMessage);

            Console.WriteLine(string.Concat("Reg===================================================================================================================", TypeKey));
        }

        private void OnUpdateCountMessage(UpdateCountMessage pMsg) {
            if (pMsg.Type == SignalRCode.CounterRolling) {
                ExecuteReactFunction("app2maryBridge.refresh()");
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
        public override void Run_SearchCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('SEARCH','{this.FunctionCd}','{UpdateUserRid}','{UpdateAuthRid}')");
            base.Run_SearchCommand();
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View            
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('{pActionType}','{pFunctionCd}','{UpdateUserRid}','{UpdateAuthRid}')");
        }
    }
}
