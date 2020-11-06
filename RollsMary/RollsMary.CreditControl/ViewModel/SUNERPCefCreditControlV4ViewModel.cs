using CefSharp;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.CreditControl.Helper;
using RollsMary.CreditControl.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Forms.Integration;

namespace RollsMary.CreditControl.ViewModel {

    public class SUNERPCefCreditControlV4ViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            _winFormsBrowser.Dispose();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SUNERPCefCreditControlV4ViewModel>(TypeKey);
        }

        private CreditControlRepository _repository = new CreditControlRepository();
        private string __sunerp_url_item_code = "SUNERP_CLIENT_URL";
        private string __function_url = "CreditControlV4";
        private Base.Service.IBaseRepository _baserepository = new Base.Service.BaseRepository();

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SUNERP_CEFCREDITCONTRLV4;
            ModuleTitle = Lang.typeSUNERP_CEFCREDITCONTRLV4_CORE;
            TitleName = Lang.typeSUNERP_CEFCREDITCONTRLV4_CORE;
            //this.PropertyChanged += VMPropertyChanged;
            base.Set_ViewModel();
        }



        public WindowsFormsHost MyWindowsFormsHost {
            get {
                if (SysInfo.IsDownTimeMode) {
                    __sunerp_url_item_code = "SUNERP_CLIENT_DOWNTIME_URL";
                }

                var sysMode = SysInfo.mSysTable.Where(w => w.wItemCode == __sunerp_url_item_code && w.wType == "SYS").FirstOrDefault();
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
            //var sysMode = Share.Global.SysInfo.mSysTable.Where(w => w.wItemCode == __sunerp_url_item_code && w.wType == "SYS").FirstOrDefault();
            //WinFormsBrowser.Load(sysMode.wValue + (sysMode.wValue.EndsWith("/") ? "" : "/") + __function_url);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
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

            //Console.WriteLine(string.Concat("Reg===================================================================================================================", TypeKey));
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
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('{pActionType}','{pFunctionCd}','{UpdateUserRid}','{UpdateAuthRid}')");
        }

        public async void PopUpAgentRemark(string pAgentCodeIn) {
            var _AgentRemarkResult = new List<Base.BaseService.GetAgentRemarkHisForAgentSummayResult>();

            Base.BaseService.GetAgentRemarkHistoryRp _agentRemarkHistoryRp = await _baserepository.GetAgentRemarkHistoryListAsync(new Base.BaseService.GetAgentRemarkHistoryRt() {
                pAgentCodeIn = pAgentCodeIn,
                pCompNo = LoginInfo.wCompNo,
                pUserRid = LoginInfo.wUserRid ?? 0,
                pForFunc = "",
                pLocation = ""
            });

            if (_agentRemarkHistoryRp.mLst != null)
                _agentRemarkHistoryRp.mLst.ToList().ForEach(e => _AgentRemarkResult.Add(e.CastWithPropertyNames<Base.BaseService.GetAgentRemarkHisForAgentSummayResult>()));

            new Task(() => CreatePopup_AgentRemark(pAgentCodeIn, _AgentRemarkResult.ToArray())).Start();
        }
    }
}
