using CefSharp;
using CefSharp.WinForms;
using CRM.Booking.Helper;
using Newtonsoft.Json;
using RollsMary.Base.IVRService;
using RollsMary.Base.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.ComponentModel;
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

        public void Unloaded() {
            _winFormsBrowser.Dispose();
            _winFormsBrowser = null;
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
            var REQBOOKING = LoginInfo.RoleFunctionList.Where(x => x.wFunctionCd == "REQBOOKING").ToList();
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

        #region 打電話
        private string __dailGuid; // 撥號標識，用於重撥
        private string __dailAgentCodeIn; // 撥號用戶
        private BackgroundWorker __dailWorker; // 撥號線程

        public string AllowCiscoIVR {
            get {
                var __allowCiscoIVR = SysInfo.mSysTable.FirstOrDefault(x => x.wItemCode == "ALLOW_CISCO_IVR" && x.wType == "SYS" && x.wCompNo == LoginInfo.wCompMainNo)?.wValue ?? string.Empty;
                if (string.IsNullOrWhiteSpace(__allowCiscoIVR)) {
                    __allowCiscoIVR = SysInfo.mSysTable.FirstOrDefault(x => x.wItemCode == "ALLOW_CISCO_IVR" && x.wType == "SYS")?.wValue ?? string.Empty;
                }

                return __allowCiscoIVR;
            }
        }

        public void DailToAgent(string pAgentCodeIn, string pTel, string pTelCountryCd) {
            if (!string.IsNullOrWhiteSpace(pAgentCodeIn) && !string.IsNullOrWhiteSpace(pTel)) {
                var _wMainCompNo = LoginInfo.wCompMainNo;
                var _wTelExt_Out = LoginInfo.wExt.ToString();
                var _wTelExt_In = LoginInfo.TelExt;
                var _wAgentCodeIn = pAgentCodeIn;
                var _wTel = pTel;
                var _wCountryCode = pTelCountryCd;

                this.ClickToDial(_wAgentCodeIn, _wMainCompNo, _wTelExt_Out, _wTelExt_In, _wTel, _wCountryCode);
            }
        }

        private void ClickToDial(string pAgentCodeIn, int pMainCompNo, string pTelExt_Out, string pTelExt_In, string pTel, string pCountryCode) {
            string _errorMsg = string.Empty;

            this.__dailWorker?.CancelAsync();
            this.__dailWorker = RollsMary.Share.Helper.BgWorker.DoWork(
                () => {
                    if (string.IsNullOrWhiteSpace(pAgentCodeIn)) {
                        _errorMsg = Lang.txtMissingDialAgentCodeIn;

                    } else if (pTelExt_Out.TryParse<long>() <= 0) {
                        _errorMsg = Lang.msgInfoIVRMissingTelExt;

                    } else if (!SysInfo.SignalRConnected && AllowCiscoIVR == "Y") {
                        _errorMsg = Lang.glabal_msgRetryForSignalRDisconnected;

                    } else if (string.IsNullOrWhiteSpace(pTel)) {
                        _errorMsg = Lang.txtNo + Lang.global_txtTelNo;

                    } else {
                        var _wTel = pTel;
                        if (pTel.Contains("-"))
                            pTel = pTel.Substring(pTel.IndexOf('-'), pTel.Length - pTel.IndexOf('-')).Replace("-", "");

                        if (string.IsNullOrEmpty(pCountryCode)) {
                            if (_wTel.Contains("-")) {
                                pCountryCode = _wTel.Substring(0, _wTel.IndexOf('-'));
                            }
                        }

                        if (pCountryCode != null)
                            pCountryCode = pCountryCode.Replace("+", "").Trim();

                        var _oldGuid = (pAgentCodeIn == __dailAgentCodeIn ? __dailGuid : string.Empty) ?? string.Empty;
                        var _repository = new IVRRepository();

                        SetCiscoAPIRp _rp = null;
                        if (string.IsNullOrWhiteSpace(_oldGuid)) {
                            var _rt = new SetAPIClickToDialRt() {
                                bMainCompNo = pMainCompNo,
                                pAgentCodeIn = pAgentCodeIn,
                                pTelExt_Out = pTelExt_Out,
                                pTelExt_In = pTelExt_In,
                                pCountryCode = pCountryCode,
                                pTel = pTel,
                                bIp = LoginInfo.wCurrentIp
                            };

                            _rp = _repository.SetAPIClickToDial(_rt);
                        } else {
                            var _rt = new SetAPIRedialRt() {
                                bMainCompNo = pMainCompNo,
                                pAgentCodeIn = pAgentCodeIn,
                                pOldGuid = _oldGuid,
                                pTelExt_Out = pTelExt_Out,
                                pTelExt_In = pTelExt_In,
                                pCountryCode = pCountryCode,
                                pTel = pTel,
                                bIp = LoginInfo.wCurrentIp
                            };

                            _rp = _repository.SetAPIRedial(_rt);
                        }

                        if (string.Compare(_rp?.data?.status, "OK", true) == 0) {
                            this.__dailGuid = _rp.guid;
                            this.__dailAgentCodeIn = pAgentCodeIn;
                        } else {
                            string _errMsg = "";

                            if (_rp?.msg != "OK")
                                _errMsg = "\r\n" + _rp.msg;

                            if (!string.IsNullOrWhiteSpace(_rp?.data?.error))
                                _errMsg += "\r\n" + _rp.data.error;

                            _errorMsg = Lang.txtDial + Lang.msgErrFail + "(" + _wTel + ")" + _errMsg;
                        }
                    }
                },
                () => {
                    if (!string.IsNullOrWhiteSpace(_errorMsg)) {
                        ShowMessage(DialogType.Caution, _errorMsg);
                    } else {
                        ShowMessage(DialogType.Information, Lang.txtDialing);
                    }
                },
                e => {
                    ShowMessage(DialogType.Caution, e.Message);
                });
        }
        #endregion

    }
}
