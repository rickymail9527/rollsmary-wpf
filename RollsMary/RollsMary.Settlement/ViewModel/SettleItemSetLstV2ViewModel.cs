using CefSharp;
using Newtonsoft.Json;
using RollsMary.Settlement.Helper;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows;
using System.Windows.Forms.Integration;

namespace RollsMary.Settlement.ViewModel {
    public class SettleItemSetLstV2ViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            _winFormsBrowser.Dispose();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleItemSetLstV2ViewModel>(TypeKey);
        }

        private ISettlementRepository __repository;
        private string __sunerp_url_item_code = "SUNERP_CLIENT_URL";
        private string __function_url = "SettleItemSetV2";

        public SettleItemSetLstV2ViewModel() {
            __repository = new SettlementRepository();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SUNERP_SETTLEITEMSETLSTV2;
            ModuleTitle = Lang.typeSUNERP_SETTLEITEMSETLSTV2_Core;
            TitleName = Lang.typeSUNERP_SETTLEITEMSETLSTV2_Core;
            base.Set_ViewModel();
        }

        public WindowsFormsHost SettleItemSetLstV2WindowsFormsHost {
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
        public override void Preload() {
            //Set_CommandEnable(CommandLst.SaveCommand, false);
            //SearchCommand直接在React 搜尋
            base.Set_CommandEnable(CommandLst.SearchCommand, false);
            base.Set_CommandEnable(CommandLst.ResetCommand, false);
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

        public override void Run_SearchCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('SEARCH','{this.FunctionCd}','{base.UpdateUserRid}','{base.UpdateAuthRid}')");
            base.Run_SaveCommand();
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

        public override void Run_ExportCommand() {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('EXPORT','{this.FunctionCd}','{base.UpdateUserRid}','{base.UpdateAuthRid}')");
            base.Run_PrintCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('{pActionType}','{pFunctionCd}','{base.UpdateUserRid}','{base.UpdateAuthRid}')");

        }

        public void OnExportData(string paramJson) {
            SettleItemSetLstV2ExParamModel param;
            param = JsonConvert.DeserializeObject<SettleItemSetLstV2ExParamModel>(paramJson);
            string strExtend = string.Format("pCompNo={0}&pYearMth={1}&pRollTypeCode={2}&pCurrCode={3}&pType={4}&pStatus={5}&pAgentCodeIn={6}&pAgentSrcMode={7}&pAgentCName={8}&" +
                                             "pAgentEName={9}&pTel={10}&pLang={11}&pOpenFrDate={12}&pOpenToDate={13}&pCommRate={14}&pDrinkRate={15}&pRollingOnly={16}&pReport={17}&pLineGrp={18}&" +
                                             "pCompMainNo={19}&pCageCodeIn={20}",
                                            param.CompNo, param.YearMth, param.RollTypeCode, param.CurrCode, "I", param.Status, param.AgentCodeIn, param.AgentSrcMode, param.AgentCName, param.AgentEName, param.Tel, param.Lang,
                                            param.OpenFrDate, param.OpenToDate, param.CommRate, param.DrinkRate, param.RollingOnly, "rSettleItemSetV2", LoginInfo.wLineGrp, LoginInfo.wCompMainNo, param.CageCodeIn);

            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await __repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            }
        }

    }
}
