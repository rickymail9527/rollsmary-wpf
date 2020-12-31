using CefSharp;
using RollsMary.Base.Model;
using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows;
using System.Windows.Forms.Integration;
using RollsMary.Base.Helper;
using System.Windows.Controls;
using System.Windows.Input;
using GalaSoft.MvvmLight.Command;

namespace RollsMary.Base.ViewModel.Popup
{
    public class PopupCRMPreferenceProfileSettingViewModel : ViewModelBase
    {
        public override void Cleanup()
        {
            base.Cleanup();
            _winFormsBrowser.Dispose();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupCRMPreferenceProfileSettingViewModel>(TypeKey);
        }
        private string __sunerp_url_item_code = "SUNERP_CLIENT_URL";
        private string _function_url = "CRMBar/PreferenceProfile/Edit";
        private PreferenceTranModel _preferenceTran;

        public DockPanel dockpanel = new DockPanel();
        private int __webHeight = 700;
        public int webHeight
        {
            get { return __webHeight; }
            set { Set(() => webHeight, ref __webHeight, value); }
        }

        private ICommand __cancelCommand;
        public ICommand CancelCommand
        {
            get
            {
                if (__cancelCommand == null)
                {
                    __cancelCommand = new RelayCommand(OnCancelCommand);
                }
                return __cancelCommand;
            }
        }
        public void OnCancelCommand()
        {
            base.PopupClose();
        }

        public override void Set_ViewModel()
        {
            FunctionCd = ViewModelCode.MDAGENTINFODTL;
            base.Set_ViewModel();
        }

        public CefSharp.WinForms.ChromiumWebBrowser _winFormsBrowser;

        public WindowsFormsHost MyWindowsFormsHost
        {
            get
            {
                if (SysInfo.IsDownTimeMode)
                {
                    __sunerp_url_item_code = "SUNERP_CLIENT_DOWNTIME_URL";
                }

                var sysMode = SysInfo.mSysTable.Where(w => w.wItemCode == __sunerp_url_item_code && w.wType == "SYS").FirstOrDefault();
                if (sysMode == null || string.IsNullOrWhiteSpace(sysMode.wValue))
                {
                    ShowMessage(DialogType.Warning, Lang.msgNotSetClientURL);
                    return null;
                }
                if (_winFormsBrowser == null)
                {
                    _winFormsBrowser = new CefSharp.WinForms.ChromiumWebBrowser(sysMode.wValue + (sysMode.wValue.EndsWith("/") ? "" : "/") + _function_url);
                    //_winFormsBrowser = new CefSharp.WinForms.ChromiumWebBrowser("http://localhost:3000/" + _function_url);
                    _winFormsBrowser.JavascriptObjectRepository.Register("MaryVM", new MaryToReactFunction(this), true);
                    _winFormsBrowser.MenuHandler = new MenuHandler();
                    //_winFormsBrowser.DownloadHandler = new DownloadHandler();
                    _winFormsBrowser.FrameLoadEnd += (sender, args) => {
                        if (args.Frame.IsMain)
                        {
                            _winFormsBrowser.ExecuteScriptAsync($"setLoginInfo('{SerializeLoginInfo.ToJson()}')");
                            _winFormsBrowser.ExecuteScriptAsync($"setCrmBarSelectedPreferenceTran('{SerializePreferenceTranInfo.ToJson(_preferenceTran)}')");
                        }

                    };
                }

                return new WindowsFormsHost() { Child = _winFormsBrowser };
            }
        }

        public CefSharp.WinForms.ChromiumWebBrowser WinFormsBrowser
        {
            get
            {
                return _winFormsBrowser;
            }
            set { Set(() => WinFormsBrowser, ref _winFormsBrowser, value); }
        }

        public override void Preload()
        {
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);

            if (ParamIn.bData != null)
            {
                _preferenceTran = (PreferenceTranModel)ParamIn.bData;
            }
            //base.Set_ViewModel();
            base.Preload();
        }

        //Execute js function from React
        private void ExecuteReactFunction(string functionName)
        {
            try
            {
                _winFormsBrowser.ExecuteScriptAsync(functionName);

            }
            catch (Exception e)
            {
                MessageBox.Show("Error while executing Javascript: " + e.Message, "Error", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }


        public override void Run_SaveCommand()
        {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('SAVE','{this.FunctionCd}','{UpdateUserRid}','{UpdateAuthRid}')");
            base.Run_SaveCommand();
        }
        public override void Run_AddCommand()
        {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('INSERT','{this.FunctionCd}','{UpdateUserRid}','{UpdateAuthRid}')");
            base.Run_AddCommand();
        }

        public override void Run_PreviewCommand()
        {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('PREVIEW','{this.FunctionCd}','{UpdateUserRid}','{UpdateAuthRid}')");
            base.Run_PreviewCommand();
        }

        public override void Run_PrintCommand()
        {
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('PRINT','{this.FunctionCd}','{UpdateUserRid}','{UpdateAuthRid}')");
            base.Run_PrintCommand();
        }

        public override void Run_CloseCommand()
        {
            base.Run_CloseCommand();
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam)
        {
            // Core View            
            ExecuteReactFunction($"app2maryBridge.informComponentWithCheckActionCodeSuccess('{pActionType}','{pFunctionCd}','{UpdateUserRid}','{UpdateAuthRid}')");
        }
    }
}
