using CefSharp;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Others.Helper;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows;
using System.Windows.Forms.Integration;

namespace RollsMary.Others.ViewModel {
    public class InstantRebateApplTokenCefViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            _winFormsBrowser.Dispose();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<InstantRebateApplTokenCefViewModel>(TypeKey);
        }

        private string __sunerp_url_item_code = "SUNERP_CLIENT_URL";
        private string __function_url = "InstantRebateApplToken";

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SUNERP_INSREBATEAPPLICATIONTOKEN;
            ModuleTitle = Lang.typeSUNERP_INSREBATEAPPLICATIONTOKEN_Core;
            TitleName = Lang.typeSUNERP_INSREBATEAPPLICATIONTOKEN_Core;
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
                //if (_winFormsBrowser == null) {
                _winFormsBrowser = new CefSharp.WinForms.ChromiumWebBrowser(sysMode.wValue + (sysMode.wValue.EndsWith("/") ? "" : "/") + __function_url);
                //_winFormsBrowser = new CefSharp.WinForms.ChromiumWebBrowser("http://localhost:3000/" + __function_url);
                _winFormsBrowser.JavascriptObjectRepository.Register("MaryVM", new MaryToReactFunction(this), true);
                _winFormsBrowser.MenuHandler = new MenuHandler();
                _winFormsBrowser.DownloadHandler = new DownloadHandler();
                _winFormsBrowser.FrameLoadEnd += (sender, args) => {
                    if (args.Frame.IsMain) {
                        _winFormsBrowser.ExecuteScriptAsync($"setLoginInfo('{SerializeLoginInfo.ToJson()}')");
                    }
                };
                //}

                return new WindowsFormsHost() { Child = _winFormsBrowser };
            }
        }

        private CefSharp.WinForms.ChromiumWebBrowser _winFormsBrowser;

        //public CefSharp.WinForms.ChromiumWebBrowser WinFormsBrowser {
        //    get {
        //        return _winFormsBrowser;
        //    }
        //}

        public override void Preload() {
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

        public override void Run_CloseCommand(PopupResultType pResult) {
            Messenger.Default.Send(new Base.Model.FunctionMessage {
                pNamespace = "RollsMary.Agent.View.AgentRecentRemarkHisView",
                pLibraryName = "RollsMary.Agent.dll",
                pMenuFunctionCd = ViewModelCode.AGENTRECENTREMARKHIS,
                pPassBackKey = ParentTypeKey,
                pReturnMsg = new PopupReturnMessage() {
                    pFunctionCd = FunctionCd,
                    pResult = pResult,
                    pResultModel = ParamOut
                }
            });
        }
    }
}
