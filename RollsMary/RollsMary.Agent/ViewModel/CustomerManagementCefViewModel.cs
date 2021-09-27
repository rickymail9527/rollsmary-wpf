using CefSharp;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Agent.Helper;
using RollsMary.Agent.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows;
using System.Windows.Forms.Integration;

namespace RollsMary.Agent.ViewModel {

    public class CustomerManagementCefViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            _winFormsBrowser.Dispose();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CustomerManagementCefViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();
        private Base.Service.IBaseRepository _baserepository = new Base.Service.BaseRepository();
        private string __sunerp_url_item_code = "SUNERP_CLIENT_URL";
        private string __function_url = "customermanagement";

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SUNERP_CUSTOMERMANAGEMENT;
            ModuleTitle = Lang.typeSUNERP_CUSTOMERMANAGEMENT_CORE;
            TitleName = Lang.typeSUNERP_CUSTOMERMANAGEMENT_CORE;
            base.Set_ViewModel();
        }
        

        public WindowsFormsHost MyWindowsFormsHost {
            get {
                if (SysInfo.IsDownTimeMode) {
                    __sunerp_url_item_code = "SUNERP_CLIENT_DOWNTIME_URL";
                }

                string _foreign = !new string[] { "philippines", "vietnam", "cambodia" }.Contains(LoginInfo.wLocation) ? "" : "_FOREIGN";
                var sysMode = SysInfo.mSysTable.Where(w => w.wItemCode == (__sunerp_url_item_code + _foreign) && w.wType == "SYS").FirstOrDefault();
                if (sysMode == null || string.IsNullOrWhiteSpace(sysMode.wValue)) {
                    return null;
                }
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

        //private void OnUpdateCountMessage(UpdateCountMessage pMsg) {
        //    if (pMsg.Type == SignalRCode.CounterRolling) {
        //        ExecuteReactFunction("app2maryBridge.refresh()");
        //    }
        //}


        public override void Run_SaveCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('SAVE','{this.FunctionCd}','{UpdateUserRid}','{UpdateAuthRid}')");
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


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View 
            if (pFunctionCd == ViewModelCode.AGENTRELATEDOUTSTANDING) {
                CreatePopup(typeof(Base.View.Popup.PopupAgentRelatedOutstandingView), ViewModelCode.AGENTRELATEDOUTSTANDING, new ModelBase() { bRefNo = pParam.bRefNo, bAgentCodeIn = pParam.bAgentCodeIn, bRowID = pParam.bRowID }, true);
            } else {
                ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('{pActionType}','{pFunctionCd}','{UpdateUserRid}','{UpdateAuthRid}')");
            }
        }

        public void PopupAgentRelatedOutstanding(string pFunctionCd, string pAgentCodeIn, long pCustomerRid) {
            string _isSkip = "N";
            _isSkip = _baserepository.GetIsSkipAgentRelatedOutstandingAuthRight(LoginInfo.wUserRid ?? 0, pFunctionCd);
            Set_FunctionEvent("SKIP_AUTH", _isSkip ?? "N", typeof(string));

            Check_ActionCodeProcess(ActionType.SEARCH.ToString(), new ModelBase() { bFunctionCd = ViewModelCode.AGENTRELATEDOUTSTANDING, bRefNo = "", bAgentCodeIn = pAgentCodeIn, bRowID = pCustomerRid, bEnquiryAgentCodeIn = pAgentCodeIn }, ViewModelCode.AGENTRELATEDOUTSTANDING);
        }

        
    }
}
