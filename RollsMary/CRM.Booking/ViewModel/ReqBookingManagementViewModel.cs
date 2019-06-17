using CefSharp;
using CefSharp.WinForms;
using CRM.Booking.Helper;
using Newtonsoft.Json;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows;
using System.Windows.Forms.Integration;

namespace CRM.Booking.ViewModel {
    //OP#27404 2019-05-20 訂務需求管理頁面
    public class ReqBookingManagementViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            _winFormsBrowser.Dispose();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ReqBookingManagementViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.REQBOOKINGMANAGEMENT;
            TitleName = Lang.typeREQBOOKINGMANAGEMENT_Core;
            base.Set_ViewModel();
        }

        private ChromiumWebBrowser _winFormsBrowser;
        public WindowsFormsHost ReqBookingManagementWindowsFormsHost {
            get {
                var sysMode = RollsMary.Share.Global.SysInfo.mSysTable.Where(w => w.wItemCode == "SUNERP_CLIENT_URL" && w.wType == "SYS").FirstOrDefault();
                if (sysMode == null || string.IsNullOrWhiteSpace(sysMode.wValue)) {
                    ShowMessage(DialogType.Warning, Lang.msgNotSetClientURL);
                    return null;
                }
                _winFormsBrowser = new ChromiumWebBrowser(sysMode.wValue + (sysMode.wValue.EndsWith("/") ? "" : "/") + "CRM/ReqBookingManagement");
                _winFormsBrowser.JavascriptObjectRepository.Register("MaryVM", new MaryToReactFunction(this), true);
                _winFormsBrowser.MenuHandler = new MenuHandler();
                _winFormsBrowser.FrameLoadEnd += _winFormBrowser_FrameLoadEnd;
                return new WindowsFormsHost() { Child = _winFormsBrowser };
            }
        }

        public override void Preload() {
            base.Preload();
        }

        private void _winFormBrowser_FrameLoadEnd(object e, FrameLoadEndEventArgs eventArgs) {
            var REQBOOKING = LoginInfo.RoleFunctionList.Where(x=>x.wFunctionCd == "REQBOOKING").ToList();
            ExecuteReactFunction($"app2maryBridge.getFunctionList('{JsonConvert.SerializeObject(REQBOOKING)}')");
            ExecuteReactFunction($"setLoginInfo('{SerializeLoginInfo.ToJson()}')");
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
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('SEARCH','{this.FunctionCd}','{base.UpdateUserRid}')");
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('RESET','{this.FunctionCd}','{base.UpdateUserRid}')");
            base.Run_ResetCommand();
        }



        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('{pActionType}','{pFunctionCd}','{base.UpdateUserRid}')");
        }

    }
}
