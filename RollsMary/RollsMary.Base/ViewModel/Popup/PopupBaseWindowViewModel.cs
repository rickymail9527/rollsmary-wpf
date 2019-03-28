using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;

namespace RollsMary.Base.ViewModel.Popup {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class PopupBaseWindowViewModel : ViewModelBase {
        private string ChildTypeKey = "";
        private bool _isMouseDown = false;

        public override void Cleanup() {
            Variable.StaticPropertyChanged -= Variable_GlobalPropertyChanged;
            Messenger.Default.Unregister<ReinitializeCommandStateMessage>(ChildTypeKey, OnReinitializeCommandStateMessage);

            base.Cleanup();

            /*****一定要加***********************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupBaseWindowViewModel>(TypeKey);
            /************************************************/
        }

        #region Commands Binding

        public ICommand CoreResetCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableResetCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.ResetCommand);
                }
                return null;
            }
        }

        public ICommand CoreSearchCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableSearchCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.SearchCommand);
                }
                return null;
            }
        }

        public ICommand CoreAddCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableAddCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.AddCommand);
                }
                return null;
            }
        }

        public ICommand CoreSaveCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableSaveCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.SaveCommand);
                }
                return null;
            }
        }

        public ICommand CoreSavePrintCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableSavePrintCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.SavePrintCommand);
                }
                return null;
            }
        }

        public ICommand CoreDelCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableDelCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.DelCommand);
                }
                return null;
            }
        }

        public ICommand CorePrintCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnablePrintCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.PrintCommand);
                }
                return null;
            }
        }

        public ICommand CorePreviewCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnablePreviewCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.PreviewCommand);
                }
                return null;
            }
        }

        public ICommand CoreExportCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableExportCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.ExportCommand);
                }
                return null;
            }
        }

        public ICommand CoreApproveCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableApproveCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.ApproveCommand);
                }
                return null;
            }
        }

        public ICommand CoreSMSCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableSMSCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.SMSCommand);
                }
                return null;
            }
        }

        public ICommand CoreExt1Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.Ext1Command);
                }
                return null;
            }
        }

        public ICommand CoreExt2Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.Ext2Command);
                }
                return null;
            }
        }

        public ICommand CoreExt3Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.Ext3Command);
                }
                return null;
            }
        }

        public ICommand CoreExt4Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.Ext4Command);
                }
                return null;
            }
        }

        public ICommand CoreExt5Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.Ext5Command);
                }
                return null;
            }
        }

        public ICommand CoreCloseCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.CloseCommand);
                }
                return null;
            }
        }

        public ICommand CoreCloseF12Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.CloseCommand);
                }
                return null;
            }
        }

        public ICommand EscCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.CloseCommand);
                }
                return null;
            }
        }

        public bool IsEnableResetCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.ResetCommand);
                }
                return false;
            }
        }

        public bool IsEnableSearchCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.SearchCommand);
                }
                return false;
            }
        }

        public bool IsEnableAddCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.AddCommand);
                }
                return false;
            }
        }

        public bool IsEnableSaveCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.SaveCommand);
                }
                return false;
            }
        }

        public bool IsEnableSavePrintCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.SavePrintCommand);
                }
                return false;
            }
        }

        public bool IsEnableDelCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.DelCommand);
                }
                return false;
            }
        }

        public bool IsEnablePrintCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.PrintCommand);
                }
                return false;
            }
        }

        public bool IsEnablePreviewCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.PreviewCommand);
                }
                return false;
            }
        }

        public bool IsEnableExportCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.ExportCommand);
                }
                return false;
            }
        }

        public bool IsEnableApproveCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.ApproveCommand);
                }
                return false;
            }
        }

        public bool IsEnableSMSCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.SMSCommand);
                }
                return false;
            }
        }

        public bool IsEnableExt1Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.Ext1Command);
                }
                return false;
            }
        }

        public bool IsEnableExt2Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.Ext2Command);
                }
                return false;
            }
        }

        public bool IsEnableExt3Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.Ext3Command);
                }
                return false;
            }
        }

        public bool IsEnableExt4Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.Ext4Command);
                }
                return false;
            }
        }

        public bool IsEnableExt5Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.Ext4Command);
                }
                return false;
            }
        }

        public bool IsEnableCloseCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.CloseCommand);
                }
                return false;
            }
        }

        public ImageSource CoreExt1Source { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).ImageSourceExt1 : null; } }
        public ImageSource CoreExt2Source { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).ImageSourceExt2 : null; } }
        public ImageSource CoreExt3Source { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).ImageSourceExt3 : null; } }
        public ImageSource CoreExt4Source { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).ImageSourceExt4 : null; } }
        public ImageSource CoreExt5Source { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).ImageSourceExt5 : null; } }

        public string CoreLabelExt1 { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).LabelExt1 : ""; } }

        public string CoreLabelExt2 { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).LabelExt2 : ""; } }

        public string CoreLabelExt3 { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).LabelExt3 : ""; } }

        public string CoreLabelExt4 { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).LabelExt4 : ""; } }

        public string CoreLabelExt5 { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).LabelExt5 : ""; } }

        public Visibility VisExt1 { get { return CoreLabelExt1 == "" ? Visibility.Collapsed : Visibility.Visible; } }

        public Visibility VisExt2 { get { return CoreLabelExt2 == "" ? Visibility.Collapsed : Visibility.Visible; } }

        public Visibility VisExt3 { get { return CoreLabelExt3 == "" ? Visibility.Collapsed : Visibility.Visible; } }

        public Visibility VisExt4 { get { return CoreLabelExt4 == "" ? Visibility.Collapsed : Visibility.Visible; } }

        public Visibility VisExt5 { get { return CoreLabelExt5 == "" ? Visibility.Collapsed : Visibility.Visible; } }

        /// <summary>
        /// Function for Rebinding everything.
        /// </summary>
        public void ReBindingView() {
            RaisePropertyChanged("CoreResetCommand");
            RaisePropertyChanged("CoreSearchCommand");
            RaisePropertyChanged("CoreAddCommand");
            RaisePropertyChanged("CoreSaveCommand");
            RaisePropertyChanged("CoreSavePrintCommand");
            RaisePropertyChanged("CoreDelCommand");
            RaisePropertyChanged("CorePrintCommand");
            RaisePropertyChanged("CorePreviewCommand");
            RaisePropertyChanged("CoreExportCommand");
            RaisePropertyChanged("CoreApproveCommand");
            RaisePropertyChanged("CoreSMSCommand");
            RaisePropertyChanged("CoreExt1Command");
            RaisePropertyChanged("CoreExt2Command");
            RaisePropertyChanged("CoreExt3Command");
            RaisePropertyChanged("CoreExt4Command");
            RaisePropertyChanged("CoreExt5Command");
            RaisePropertyChanged("CoreCloseCommand");
            RaisePropertyChanged("CoreCloseF12Command");
            RaisePropertyChanged("EscCommand");

            RaisePropertyChanged("IsEnableResetCommand");
            RaisePropertyChanged("IsEnableSearchCommand");
            RaisePropertyChanged("IsEnableAddCommand");
            RaisePropertyChanged("IsEnableSaveCommand");
            RaisePropertyChanged("IsEnableSavePrintCommand");
            RaisePropertyChanged("IsEnableDelCommand");
            RaisePropertyChanged("IsEnablePrintCommand");
            RaisePropertyChanged("IsEnablePreviewCommand");
            RaisePropertyChanged("IsEnableExportCommand");
            RaisePropertyChanged("IsEnableApproveCommand");
            RaisePropertyChanged("IsEnableSMSCommand");
            RaisePropertyChanged("IsEnableExt1Command");
            RaisePropertyChanged("IsEnableExt2Command");
            RaisePropertyChanged("IsEnableExt3Command");
            RaisePropertyChanged("IsEnableExt4Command");
            RaisePropertyChanged("IsEnableExt5Command");
            RaisePropertyChanged("IsEnableCloseCommand");

            RaisePropertyChanged("CoreExt1Source");
            RaisePropertyChanged("CoreExt2Source");
            RaisePropertyChanged("CoreExt3Source");
            RaisePropertyChanged("CoreExt4Source");
            RaisePropertyChanged("CoreExt5Source");

            RaisePropertyChanged("CoreLabelExt1");
            RaisePropertyChanged("CoreLabelExt2");
            RaisePropertyChanged("CoreLabelExt3");
            RaisePropertyChanged("CoreLabelExt4");
            RaisePropertyChanged("CoreLabelExt5");

            RaisePropertyChanged("VisReset");
            RaisePropertyChanged("VisSearch");
            RaisePropertyChanged("VisAdd");
            RaisePropertyChanged("VisSave");
            RaisePropertyChanged("VisSavePrint");
            RaisePropertyChanged("VisDel");
            RaisePropertyChanged("VisPrint");
            RaisePropertyChanged("VisPreview");
            RaisePropertyChanged("VisExport");
            RaisePropertyChanged("VisApprove");
            RaisePropertyChanged("VisSMS");
            RaisePropertyChanged("VisClose");

            RaisePropertyChanged("VisExt1");
            RaisePropertyChanged("VisExt2");
            RaisePropertyChanged("VisExt3");
            RaisePropertyChanged("VisExt4");
            RaisePropertyChanged("VisExt5");

            RaisePropertyChanged("PopupButton");
            RaisePropertyChanged("ScrollBarVisibility");
        }

        #endregion Commands Binding

        private RelayCommand _WindowLoaded;
        private bool _IsPopupButton = true;

        #region Command Ext setting

        public Visibility PopupButton { get { return _IsPopupButton ? Visibility.Visible : Visibility.Collapsed; } }

        private bool __allowButtonBar = true;

        public bool AllowButtonBar {
            get { return __allowButtonBar; }
            set { Set(() => AllowButtonBar, ref __allowButtonBar, value); }
        }

        //Function for Collapsed when button off.
        //public Visibility VisReset { get { return IsEnableResetCommand ? Visibility.Visible : Visibility.Collapsed; } }
        //public Visibility VisSearch { get { return IsEnableSearchCommand ? Visibility.Visible : Visibility.Collapsed; } }
        //public Visibility VisAdd { get { return IsEnableAddCommand ? Visibility.Visible : Visibility.Collapsed; } }
        //public Visibility VisSave { get { return IsEnableSaveCommand ? Visibility.Visible : Visibility.Collapsed; } }
        //public Visibility VisSavePrint { get { return IsEnableSavePrintCommand ? Visibility.Visible : Visibility.Collapsed; } }
        //public Visibility VisDel { get { return IsEnableDelCommand ? Visibility.Visible : Visibility.Collapsed; } }
        //public Visibility VisPrint { get { return IsEnablePrintCommand ? Visibility.Visible : Visibility.Collapsed; } }
        //public Visibility VisPreview { get { return IsEnablePreviewCommand ? Visibility.Visible : Visibility.Collapsed; } }
        //public Visibility VisExport { get { return IsEnableExportCommand ? Visibility.Visible : Visibility.Collapsed; } }
        //public Visibility VisApprove { get { return IsEnableApproveCommand ? Visibility.Visible : Visibility.Collapsed; } }
        //public Visibility VisSMS { get { return IsEnableSMSCommand ? Visibility.Visible : Visibility.Collapsed; } }
        //public Visibility VisClose { get { return IsEnableCloseCommand ? Visibility.Visible : Visibility.Collapsed; } }

        #endregion Command Ext setting

        /// <summary>
        /// Initializes a new instance of the PopupBaseWindowViewModel class.
        /// </summary>
        public PopupBaseWindowViewModel() {

            //PopupMaxHeight = System.Windows.SystemParameters.PrimaryScreenHeight * 90 / 100;

            //For Setting Content
            Messenger.Default.Register<PopupBindingMessage>(this, m => {
                ParentWindow = m.pWindow;
                CurrentView = m.pView;
                _IsPopupButton = m.IsPopupButton;
                ((ViewModelBase)m.pView.DataContext).PageActionType = m.pActionType;
                ((ViewModelBase)m.pView.DataContext).IsPopup = true;
                ((ViewModelBase)m.pView.DataContext).ParentWindow = m.pWindow;
                ((ViewModelBase)m.pView.DataContext).ParamIn = m.pParam;
                ((ViewModelBase)m.pView.DataContext).PopupAuthorized(m.pAuthorized);
                //((ViewModelBase)m.pView.DataContext).Preload();
                if (String.IsNullOrEmpty(m.pTitleBarText))
                    PageTitle = ((ViewModelBase)m.pView.DataContext).TitleName;
                else
                    PageTitle = m.pTitleBarText;

                //var flag = CurrentView.GetType().Name;
                //因為pScrollBarVisibility Default Value沒有起作用，所以暫時改為GetType的方式
                ScrollBarVisibility = m.pScrollBarVisibility;
                // ScrollBarVisibility = (CurrentView.GetType().Name == "AgentSummaryView" || CurrentView.GetType().Name == "PlaceCustDtlView") ? ScrollBarVisibility.Disabled : ScrollBarVisibility.Auto;

                ReBindingView();
                Messenger.Default.Unregister<PopupBindingMessage>(this);
                PopupWindowState = m.IsFullScreen ? WindowState.Maximized : WindowState.Normal;
                PopupMaxHeight = m.IsFullScreen ? System.Windows.Forms.Screen.PrimaryScreen.WorkingArea.Height : SystemParameters.PrimaryScreenHeight * 90 / 100;
                PopupMaxWidth = m.IsFullScreen ? System.Windows.Forms.Screen.PrimaryScreen.WorkingArea.Width : 1300;

                ChildTypeKey = m.pTypeKey;
                Messenger.Default.Register<ReinitializeCommandStateMessage>(ChildTypeKey, OnReinitializeCommandStateMessage);
            });

            //Messenger.Default.Register<PopupUpdateTitleMessage>(this, m =>
            //{
            //    PageTitle = m.pPageTitle;
            //    Messenger.Default.Unregister<PopupUpdateTitleMessage>(this);
            //});

            SetCommand_Enable();
            SetCommand_Visible();
            ReBindingCommand();
            //Attach Global Property
            Variable.StaticPropertyChanged += Variable_GlobalPropertyChanged;
        }

        //for popup command isenabled changed, like code in ForeignGameSiteView->SaveData
        private void SetCommand_Enable() {
            Messenger.Default.Register<BtnEnableMessage>(this, m => {
                RaisePropertyChanged(m.pbutton);
            });
        }

        private void SetCommand_Visible() {
            Messenger.Default.Register<BtnVisibleMessage>(this, m => {
                RaisePropertyChanged(m.pbutton);
            });
        }

        //for popup command refresh Binding
        private void ReBindingCommand() {
            Messenger.Default.Register<BtnCommandMessage>(this, m => {
                RaisePropertyChanged(m.pbutton);
            });
        }


        #region Window Setting

        private BaseCore _currentView;

        public BaseCore CurrentView {
            get { return _currentView; }
            set {
                Set(() => CurrentView, ref _currentView, value);
                this.ParentWindow.Left = (System.Windows.SystemParameters.PrimaryScreenWidth - 1400) / 2;
            }
        }

        private string _pageTitle;

        public string PageTitle {
            get { return _pageTitle; }
            set {
                Set(() => PageTitle, ref _pageTitle, value);
            }
        }

        private WindowState __popupWindowState = WindowState.Normal;
        public WindowState PopupWindowState { get { return __popupWindowState; } set { Set(() => PopupWindowState, ref __popupWindowState, value); } }

        private double __popupMaxWidth = 1300;
        public double PopupMaxWidth { get { return __popupMaxWidth; } set { Set(() => PopupMaxWidth, ref __popupMaxWidth, value); } }

        private double __popupMaxHeight = 1300;
        public double PopupMaxHeight { get { return __popupMaxHeight; } set { Set(() => PopupMaxHeight, ref __popupMaxHeight, value); } }


        private ScrollBarVisibility _scrollBarVisibility = ScrollBarVisibility.Auto;

        public ScrollBarVisibility ScrollBarVisibility {
            get { return _scrollBarVisibility; }
            set {
                Set(() => ScrollBarVisibility, ref _scrollBarVisibility, value);
            }
        }
        #endregion Window Setting

        #region private functions

        #region Hide Close Button

        public RelayCommand WindowLoaded {
            get {
                return _WindowLoaded ??
                       (_WindowLoaded =
                           new RelayCommand(() => IsHideClosebutton(true))
                       );
            }
        }

        private const int GWL_STYLE = -16;
        private const int WS_SYSMENU = 0x80000;

        [DllImport("user32.dll", SetLastError = true)]
        private static extern int GetWindowLong(IntPtr hWnd, int nIndex);

        [DllImport("user32.dll")]
        private static extern int SetWindowLong(IntPtr hWnd, int nIndex, int dwNewLong);

        private void IsHideClosebutton(bool pIsHide) {
            if (pIsHide) {
                var hwnd = new WindowInteropHelper(ParentWindow).Handle;
                SetWindowLong(hwnd, GWL_STYLE, GetWindowLong(hwnd, GWL_STYLE) & ~WS_SYSMENU);
            } else {
                var hwnd = new WindowInteropHelper(ParentWindow).Handle;
                SetWindowLong(hwnd, GWL_STYLE, GetWindowLong(hwnd, GWL_STYLE) | WS_SYSMENU);
            }
        }

        #endregion Hide Close Button

        private void Variable_GlobalPropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == Variable.Type.TypeKeyIsBusy.ToString()) {
                AllowButtonBar = !Variable.TypeKeyIsPopupBusy;
            }
        }

        private void OnReinitializeCommandStateMessage(ReinitializeCommandStateMessage pMessage) {
            ReBindingView();
        }

        #endregion private functions

    }
}