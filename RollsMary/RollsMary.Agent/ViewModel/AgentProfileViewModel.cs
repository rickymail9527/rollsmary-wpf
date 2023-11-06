using CefSharp;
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
    public class AgentProfileViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            _winFormsBrowser.Dispose();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentProfileViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();
        private string __sunerp_url_item_code = "SUNERP_CLIENT_URL";
        private string __function_url = "Agentprofilev2/mainpage";

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.AGENTPROFILE;
            ModuleTitle = Lang.typeAGENTPROFILE_Core;
            TitleName = Lang.typeAGENTPROFILE_Core;
            //this.PropertyChanged += VMPropertyChanged;
            base.Set_ViewModel();
        }

        public WindowsFormsHost AgentProfileWindowsFormsHost {
            get {
                if (SysInfo.IsDownTimeMode) {
                    __sunerp_url_item_code = "SUNERP_CLIENT_DOWNTIME_URL";
                }

                var sysMode = SysInfo.mSysTable.Where(w => w.wItemCode == __sunerp_url_item_code && w.wType == "SYS").FirstOrDefault();
                if (sysMode == null || string.IsNullOrWhiteSpace(sysMode.wValue)) {
                    ShowMessage(DialogType.Warning, Lang.msgNotSetClientURL);
                    return null;
                }
                //OP#30672 個人化Phase2:  Agentprofilev2/mainpage
                _winFormsBrowser = new CefSharp.WinForms.ChromiumWebBrowser(sysMode.wValue + (sysMode.wValue.EndsWith("/") ? "" : "/") + __function_url);
                _winFormsBrowser.JavascriptObjectRepository.Register("MaryVM", new MaryToReactFunction(this), true);
                _winFormsBrowser.MenuHandler = new MenuHandler();
                _winFormsBrowser.DownloadHandler = new DownloadHandler();
                return new WindowsFormsHost() { Child = _winFormsBrowser };
            }
        }

        private CefSharp.WinForms.ChromiumWebBrowser _winFormsBrowser;
        public override void Preload() {
            Set_CommandEnable(CommandLst.SaveCommand, false);
            base.Preload();
        }

        //private UcAgentViewModel __ucAgentVM;
        //public UcAgentViewModel UcAgentVM {
        //    get {
        //        if (__ucAgentVM == null) {
        //            __ucAgentVM = new UcAgentViewModel();
        //            __ucAgentVM.PropertyChanged -= __ucAgentVM_PropertyChanged;
        //            __ucAgentVM.PropertyChanged += __ucAgentVM_PropertyChanged;
        //        }
        //        return __ucAgentVM;
        //    }
        //    set { Set(() => UcAgentVM, ref __ucAgentVM, value); }
        //}

        //private void __ucAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "wAgentCodeIn":

        //            if (!string.IsNullOrEmpty(__ucAgentVM.wAgentCodeIn) && __ucAgentVM.wIsEnabled) {

        //            }

        //            break;
        //    }
        //}

        //Execute js function from React
        private void ExecuteReactFunction(string functionName) {
            try {
                _winFormsBrowser.ExecuteScriptAsync(functionName);

            } catch (Exception e) {
                MessageBox.Show("Error while executing Javascript: " + e.Message, "Error", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }


        public override void Run_SaveCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('SAVE','{this.FunctionCd}','{base.UpdateUserRid}','{base.UpdateAuthRid}')");
            base.Run_SaveCommand();
        }
        public override void Run_AddCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('INSERT','{this.FunctionCd}','{base.UpdateUserRid}','{base.UpdateAuthRid}')");
            base.Run_AddCommand();
        }

        public override void Run_PreviewCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('PREVIEW','{this.FunctionCd}','{base.UpdateUserRid}','{base.UpdateAuthRid}')");
            base.Run_PreviewCommand();
        }

        public override void Run_PrintCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('PRINT','{this.FunctionCd}','{base.UpdateUserRid}','{base.UpdateAuthRid}')");
            base.Run_PrintCommand();
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('{pActionType}','{pFunctionCd}','{base.UpdateUserRid}','{base.UpdateAuthRid}')");

        }

    }
}
