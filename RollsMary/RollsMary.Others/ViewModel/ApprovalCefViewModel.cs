using CefSharp;
using RollsMary.Base.Model;
using RollsMary.Others.Helper;
using RollsMary.Others.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows;
using System.Windows.Forms.Integration;

namespace RollsMary.Others.ViewModel {

    public class ApprovalCefViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        private string __sunerp_url_item_code = "SUNERP_CLIENT_URL";
        private string _function_url = "agentApplication";
        private ApprovalFilterModel _filter = new ApprovalFilterModel {
            actionCode = "NONE"
        };

        public override void Cleanup() {
            base.Cleanup();
            _winFormsBrowser.Dispose();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ApprovalCefViewModel>(TypeKey);
        }

        private OthersRepository _repository = new OthersRepository();
        private Base.Service.IBaseRepository _baserepository = new Base.Service.BaseRepository();

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SUNERP_APPROVAL;
            ModuleTitle = Lang.typeSUNERP_APPROVAL_Core;
            TitleName = Lang.typeSUNERP_APPROVAL_Core;
            base.Set_ViewModel();
        }

        private CefSharp.WinForms.ChromiumWebBrowser _winFormsBrowser;

        public WindowsFormsHost MyWindowsFormsHost {
            get {
                if (SysInfo.IsDownTimeMode) {
                    __sunerp_url_item_code = "SUNERP_CLIENT_DOWNTIME_URL";
                }

                var sysMode = SysInfo.mSysTable.Where(w => w.wItemCode == __sunerp_url_item_code && w.wType == "SYS").FirstOrDefault();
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
                            _winFormsBrowser.ExecuteScriptAsync($"setRoleFunctionList('{SerializeLoginInfo.SerializeRoleFunctionList()}')");
                            _winFormsBrowser.ExecuteScriptAsync($"setApprovalFilterInfo('{SerializeFilterInfo.ToJson(_filter)}')");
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
        }

        public override void Preload() {
            if (ParamIn?.bData != null) {
                _filter = (ApprovalFilterModel)ParamIn.bData;
            } else {
                _filter = new ApprovalFilterModel {
                    actionCode = "NONE"
                };
            }

            ReloadPage();

            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);

            //RegisterMessage();
            base.Preload();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd == "CREDITDTL" && pRtn?.bData is ApprovalFilterModel) {
                _filter = (ApprovalFilterModel)pRtn.bData;

                ReloadPage();
            }

            if (pFunctionCd == "SETTLEITEMSETLST") {
                _winFormsBrowser.ExecuteScriptAsync($"reloadAgentApplicationList('Y')");
            }
        }

        private void ReloadPage() {
            var sysMode = Share.Global.SysInfo.mSysTable.Where(w => w.wItemCode == __sunerp_url_item_code && w.wType == "SYS").FirstOrDefault();
            WinFormsBrowser.Load(sysMode.wValue + (sysMode.wValue.EndsWith("/") ? "" : "/") + _function_url);
            WinFormsBrowser.FrameLoadEnd += (sender, args) => {
                if (args.Frame.IsMain) {
                    _winFormsBrowser.ExecuteScriptAsync($"setApprovalFilterInfo('{SerializeFilterInfo.ToJson(_filter)}')");
                }
            };
        }

        //Execute js function from React
        private void ExecuteReactFunction(string functionName) {
            try {
                _winFormsBrowser.ExecuteScriptAsync(functionName);

            } catch (Exception e) {
                MessageBox.Show("Error while executing Javascript: " + e.Message, "Error", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        //private void RegisterMessage() {
        //    Messenger.Default.Unregister<UpdateCountMessage>(this, OnUpdateCountMessage);

        //    Messenger.Default.Register<UpdateCountMessage>(this, OnUpdateCountMessage);

        //    Console.WriteLine(string.Concat("Reg===================================================================================================================", TypeKey));
        //}

        //private void OnUpdateCountMessage(UpdateCountMessage pMsg) {
        //    if (pMsg.Type == SignalRCode.CounterRolling) {
        //        ExecuteReactFunction("app2maryBridge.refresh()");
        //    }
        //}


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

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View 
            if (pFunctionCd == ViewModelCode.AGENTRELATEDOUTSTANDING) {
                //CreatePopup(typeof(Base.View.Popup.PopupAgentRelatedOutstandingView), ViewModelCode.AGENTRELATEDOUTSTANDING, new ModelBase() { bRefNo = pParam.bRefNo, bAgentCodeIn = pParam.bAgentCodeIn, bRowID = pParam.bRowID }, true);
            } else {
                ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('{pActionType}','{pFunctionCd}','{UpdateUserRid}','{UpdateAuthRid}')");
            }
        }

        public void PopupAgentRelatedOutstanding(string pFunctionCd, string pAgentCodeIn, long pCustomerRid) {
            string _isSkip = "N";
            _isSkip = _baserepository.GetIsSkipAgentRelatedOutstandingAuthRight(LoginInfo.wUserRid ?? 0, pFunctionCd);
            Set_FunctionEvent("SKIP_AUTH", _isSkip ?? "N", typeof(string));

            //Check_ActionCodeProcess(ActionType.SEARCH.ToString(), new ModelBase() { bFunctionCd = ViewModelCode.AGENTRELATEDOUTSTANDING, bRefNo = "", bAgentCodeIn = pAgentCodeIn, bRowID = pCustomerRid, bEnquiryAgentCodeIn = pAgentCodeIn }, ViewModelCode.AGENTRELATEDOUTSTANDING);
        }
    }
}
