using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Data;
using System.Linq;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Base.View;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Base.ViewModel.Popup {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class PopupFlowWindowViewModel : ViewModelBase {

        public override void Cleanup() {
            Messenger.Default.Unregister<FlowMessage>(this, OnFlowMessage);
            Messenger.Default.Unregister<TelbWalletTranToFlowModelMessage>(this, OnTelbWalletTranToFlowModelMessage);
            Variable.StaticPropertyChanged -= Variable_GlobalPropertyChanged;
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupFlowWindowViewModel>(TypeKey);
        }

        private BaseRepository __repository = new BaseRepository();
        private FlowModel __FlowParam = null;

        #region Commands Binding

        public ICommand CoreResetCommand {
            get {
                if (CurrentView != null && IsEnableResetCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.ResetCommand);
                }
                return null;
            }
        }

        public ICommand CoreSearchCommand {
            get {
                if (CurrentView != null && IsEnableSearchCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.SearchCommand);
                }
                return null;
            }
        }

        public ICommand CoreAddCommand {
            get {
                if (CurrentView != null && IsEnableAddCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.AddCommand);
                }
                return null;
            }
        }

        public ICommand CoreSaveCommand {
            get {
                if (CurrentView != null && IsEnableSaveCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.SaveCommand);
                }
                return null;
            }
        }

        public ICommand CoreSavePrintCommand {
            get {
                if (CurrentView != null && IsEnableSavePrintCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.SavePrintCommand);
                }
                return null;
            }
        }

        public ICommand CoreDelCommand {
            get {
                if (CurrentView != null && IsEnableDelCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.DelCommand);
                }
                return null;
            }
        }

        public ICommand CorePrintCommand {
            get {
                if (CurrentView != null && IsEnablePrintCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.PrintCommand);
                }
                return null;
            }
        }

        public ICommand CorePreviewCommand {
            get {
                if (CurrentView != null && IsEnablePreviewCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.PreviewCommand);
                }
                return null;
            }
        }

        public ICommand CoreExportCommand {
            get {
                if (CurrentView != null && IsEnableExportCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.ExportCommand);
                }
                return null;
            }
        }

        public ICommand CoreApproveCommand {
            get {
                if (CurrentView != null && IsEnableApproveCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.ApproveCommand);
                }
                return null;
            }
        }

        public ICommand CoreSMSCommand {
            get {
                if (CurrentView != null && IsEnableSMSCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.SMSCommand);
                }
                return null;
            }
        }

        public ICommand CoreExt1Command {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.Ext1Command);
                }
                return null;
            }
        }

        public ICommand CoreExt2Command {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.Ext2Command);
                }
                return null;
            }
        }

        public ICommand CoreExt3Command {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.Ext3Command);
                }
                return null;
            }
        }

        public ICommand CoreExt4Command {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.Ext4Command);
                }
                return null;
            }
        }

        public ICommand CoreExt5Command {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.Ext5Command);
                }
                return null;
            }
        }

        private ICommand __CoreCloseCommand;
        public ICommand CoreCloseCommand {
            get {
                if (__CoreCloseCommand == null) {
                    __CoreCloseCommand = new RelayCommand(() => CloseCommand());
                }
                return __CoreCloseCommand;
                //if (CurrentView != null) {
                //    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.CloseCommand);
                //}
                //return null;
            }
        }

        private ICommand __EscCommand;
        public ICommand EscCommand {
            get {
                if (__EscCommand == null) {
                    __EscCommand = new RelayCommand(() => CloseCommand());
                }
                return __EscCommand;
                //if (CurrentView != null) {
                //    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.CloseCommand);
                //}
                //return null;
            }
        }

        public bool IsEnableResetCommand {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.ResetCommand);
                }
                return false;
            }
        }

        public bool IsEnableSearchCommand {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.SearchCommand);
                }
                return false;
            }
        }

        public bool IsEnableAddCommand {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.AddCommand);
                }
                return false;
            }
        }

        public bool IsEnableSaveCommand {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.SaveCommand);
                }
                return false;
            }
        }

        public bool IsEnableSavePrintCommand {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.SavePrintCommand);
                }
                return false;
            }
        }

        public bool IsEnableDelCommand {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.DelCommand);
                }
                return false;
            }
        }

        public bool IsEnablePrintCommand {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.PrintCommand);
                }
                return false;
            }
        }

        public bool IsEnablePreviewCommand {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.PreviewCommand);
                }
                return false;
            }
        }

        public bool IsEnableExportCommand {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.ExportCommand);
                }
                return false;
            }
        }

        public bool IsEnableApproveCommand {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.ApproveCommand);
                }
                return false;
            }
        }

        public bool IsEnableSMSCommand {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.SMSCommand);
                }
                return false;
            }
        }

        public bool IsEnableExt1Command {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.Ext1Command);
                }
                return false;
            }
        }

        public bool IsEnableExt2Command {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.Ext2Command);
                }
                return false;
            }
        }

        public bool IsEnableExt3Command {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.Ext3Command);
                }
                return false;
            }
        }

        public bool IsEnableExt4Command {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.Ext4Command);
                }
                return false;
            }
        }

        public bool IsEnableExt5Command {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.Ext4Command);
                }
                return false;
            }
        }

        public bool IsEnableCloseCommand {
            get {
                if (CurrentView != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.CloseCommand);
                }
                return false;
            }
        }

        public ImageSource CoreExt1Source { get { return CurrentView != null ? ((ViewModelBase)CurrentView.DataContext).ImageSourceExt1 : null; } }
        public ImageSource CoreExt2Source { get { return CurrentView != null ? ((ViewModelBase)CurrentView.DataContext).ImageSourceExt2 : null; } }
        public ImageSource CoreExt3Source { get { return CurrentView != null ? ((ViewModelBase)CurrentView.DataContext).ImageSourceExt3 : null; } }
        public ImageSource CoreExt4Source { get { return CurrentView != null ? ((ViewModelBase)CurrentView.DataContext).ImageSourceExt4 : null; } }
        public ImageSource CoreExt5Source { get { return CurrentView != null ? ((ViewModelBase)CurrentView.DataContext).ImageSourceExt5 : null; } }

        public string CoreLabelExt1 { get { return CurrentView != null ? ((ViewModelBase)CurrentView.DataContext).LabelExt1 : ""; } }

        public string CoreLabelExt2 { get { return CurrentView != null ? ((ViewModelBase)CurrentView.DataContext).LabelExt2 : ""; } }

        public string CoreLabelExt3 { get { return CurrentView != null ? ((ViewModelBase)CurrentView.DataContext).LabelExt3 : ""; } }

        public string CoreLabelExt4 { get { return CurrentView != null ? ((ViewModelBase)CurrentView.DataContext).LabelExt4 : ""; } }

        public string CoreLabelExt5 { get { return CurrentView != null ? ((ViewModelBase)CurrentView.DataContext).LabelExt5 : ""; } }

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
        public PopupFlowWindowViewModel() {

            Messenger.Default.Unregister<TelbWalletTranToFlowModelMessage>(this, OnTelbWalletTranToFlowModelMessage);
            Messenger.Default.Register<TelbWalletTranToFlowModelMessage>(this, OnTelbWalletTranToFlowModelMessage);

            Messenger.Default.Register<FlowMessage>(this, OnFlowMessage);

            IsPopup = true;

            //For Setting Content
            Messenger.Default.Register<PopupBindingMessage>(this, m => {
                ParentWindow = m.pWindow;
                CurrentView = m.pView;
                _IsPopupButton = m.IsPopupButton;
                ((ViewModelBase)m.pView.DataContext).PageActionType = m.pActionType;
                ((ViewModelBase)m.pView.DataContext).IsFlow = true;
                ((ViewModelBase)m.pView.DataContext).IsPopup = true;
                ((ViewModelBase)m.pView.DataContext).ParentWindow = m.pWindow;
                ((ViewModelBase)m.pView.DataContext).ParamIn = m.pParam;
                ((ViewModelBase)m.pView.DataContext).PopupAuthorized(m.pAuthorized);
                ((ViewModelBase)m.pView.DataContext).FlowCd = m.pFlowParam.bFlowCd;
                //((ViewModelBase)m.pView.DataContext).Preload();
                PageTitle = ((ViewModelBase)m.pView.DataContext).TitleName;
                ReBindingView();

                __FlowParam = m.pFlowParam;
                LoadData(m.pFlowParam);

                Messenger.Default.Unregister<PopupBindingMessage>(this);
            });
            SetCommand_Enable();
            ReBindingCommand();
            //Attach Global Property
            Variable.StaticPropertyChanged += Variable_GlobalPropertyChanged;
        }

        #region Binding

        private UcFlowViewModel __UcFlowVM;
        public UcFlowViewModel UcFlowVM {
            get {
                if (__UcFlowVM == null) {
                    __UcFlowVM = new UcFlowViewModel();
                    __UcFlowVM.ViewChange += __UcFlowVM_ViewChange;
                }
                return __UcFlowVM;
            }
        }

        #endregion

        #region Window Setting

        private BaseCore _currentView;

        public BaseCore CurrentView {
            get { return _currentView; }
            set {
                Set(() => CurrentView, ref _currentView, value);
            }
        }

        private string _pageTitle;

        public string PageTitle {
            get { return _pageTitle; }
            set {
                Set(() => PageTitle, ref _pageTitle, value);
            }
        }

        #endregion Window Setting

        #region private functions

        //for popup command isenabled changed, like code in ForeignGameSiteView->SaveData
        private void SetCommand_Enable() {
            Messenger.Default.Register<BtnEnableMessage>(this, m => {
                RaisePropertyChanged(m.pbutton);
            });
        }

        //for popup command refresh Binding
        private void ReBindingCommand() {
            Messenger.Default.Register<BtnCommandMessage>(this, m => {
                RaisePropertyChanged(m.pbutton);
            });
        }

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
        void Variable_GlobalPropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == Variable.Type.TypeKeyIsBusy.ToString()) {
                AllowButtonBar = !Variable.TypeKeyIsPopupBusy;
            }
        }

        //-----------------------------------------------------------------------------------------------------

        // Add Grid View Here!!!!!
        private GridView GetGridView(string pFunctionCd, string pDisplayModel, string pFlowCd) {
            if (!string.IsNullOrEmpty(pDisplayModel))
                pDisplayModel = pDisplayModel.Replace("RollsMary.Base.Model.Flow.", "");

            var _GridView = new GridView();

            GridViewColumn _Col_wRefNo = new GridViewColumn { Header = Lang.wRefNo, CellTemplate = Application.Current.FindResource("Flow_Template_RefNo") as DataTemplate };

            GridViewColumn _Col_wCurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_wStatusBPlay = new GridViewColumn { Header = Lang.txtBPlayStatus, DisplayMemberBinding = new Binding("wStatusBPlay") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.BPlay.BPlayStatusLst.Options } };
            GridViewColumn _Col_wIOUAmount = new GridViewColumn { Header = Lang.txtIOU10k, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = new Amount10kConvertor() } };
            GridViewColumn _Col_wAmount = new GridViewColumn { Header = Lang.global_txtAmount10k, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = new Amount10kConvertor() } };
            GridViewColumn _Col_wCapitalDepositAmount = new GridViewColumn { Header = Lang.global_txtAmount10k, CellTemplate = Application.Current.FindResource("Flow_Template_CapitalDepositAmt") as DataTemplate };

            //fix bug 要像資金存入那樣... 如果點了金額 可以跳回去 20180412
            //  GridViewColumn _Col_wEasyBetWalletAmount = new GridViewColumn { Header = Lang.global_txtAmount10k, CellTemplate = Application.Current.FindResource("Flow_Template_CapitalDepositAmt") as DataTemplate };
            //原來的"金額(萬)" 要改為 "點數(萬)",加上佔比例 20180509
            GridViewColumn _Col_wEasyBetWalletAmount = new GridViewColumn { Header = Lang.wAmountPoint, CellTemplate = Application.Current.FindResource("Flow_Template_CapitalDepositAmt") as DataTemplate };
            GridViewColumn _Col_wEasyBetWalletRatioAmount = new GridViewColumn { Header = Lang.global_txtAmount10k, DisplayMemberBinding = new Binding("wRatioAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = new Amount10kConvertor() } };
            GridViewColumn _Col_wEasyBetWalletRatio = new GridViewColumn { Header = Lang.txtProportion, DisplayMemberBinding = new Binding("wRatio") { StringFormat = ConstantString.STR_PERCENT_FORMAT_SHORT } };
            GridViewColumn _Col_wEasyBetWalletRatioStr = new GridViewColumn { Header = Lang.txtBPlayRatio, DisplayMemberBinding = new Binding("wRatio") { StringFormat = ConstantString.STR_PERCENT_FORMAT_SHORT } };

            //DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = new Amount10kConvertor() } };

            GridViewColumn _Col_wAgentCode = new GridViewColumn { Header = Lang.global_txtAgent, DisplayMemberBinding = new Binding("wAgentCode_Display") };
            GridViewColumn _Col_wAgentCName = new GridViewColumn { Header = Lang.global_txtCName, DisplayMemberBinding = new Binding("wCName") };
            GridViewColumn _Col_wChipCode = new GridViewColumn { Header = Lang.wChipCode, DisplayMemberBinding = new Binding("wChipCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipCodeTypeLst.Options } };
            GridViewColumn _Col_wRolling = new GridViewColumn { Header = Lang.wRollingAmt, DisplayMemberBinding = new Binding("wRolling") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = new Amount10kConvertor() } };

            GridViewColumn _Col_wCustomerID = new GridViewColumn { Header = Lang.wTelbCustomerID, DisplayMemberBinding = new Binding("wCustomerID") };
            GridViewColumn _Col_wCustomerCName = new GridViewColumn { Header = Lang.global_txtCustName, DisplayMemberBinding = new Binding("wCustomerCName") };

            GridViewColumn _Col_wTranType_Chip = new GridViewColumn { Header = Lang.wType, DisplayMemberBinding = new Binding("wTranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipTranTypeLst.Options } };
            GridViewColumn _Col_wCashChip = new GridViewColumn { Header = Lang.global_txtAmount10k, DisplayMemberBinding = new Binding("wCashChip") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = new Amount10kConvertor() } };
            GridViewColumn _Col_wRollTypeCode = new GridViewColumn { Header = Lang.txtCapitalType, DisplayMemberBinding = new Binding("wRollTypeCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.RollTypeCodeLst.Options } };

            GridViewColumn _Col_CustCName = new GridViewColumn { Header = Lang.global_txtCustName, DisplayMemberBinding = new Binding("CustCName") };
            GridViewColumn _Col_CurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("CurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_Amount = new GridViewColumn { Header = Lang.global_txtAmount10k, DisplayMemberBinding = new Binding("Amount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = new Amount10kConvertor() } };
            GridViewColumn _Col_TelbBPlayRatio = new GridViewColumn { Header = Lang.txtBPlayRatio, DisplayMemberBinding = new Binding("TelbBPlayRatio") { StringFormat = ConstantString.STR_PERCENT_FORMAT_SHORT } };
            GridViewColumn _col_RealAmount = new GridViewColumn { Header = Lang.txtAmountActual, DisplayMemberBinding = new Binding("RealAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = new Amount10kConvertor() } };

            switch (pFunctionCd) {
                case "BPLAY_DTL":
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(new GridViewColumn { Header = Lang.txtGameSeq, DisplayMemberBinding = new Binding("wSeqNo") });
                    _GridView.Columns.Add(_Col_wStatusBPlay);
                    break;
                case "CAPITALTRAN_H_DTL":
                case "MARKERDTL":
                case "MARKERDTLV2":
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wIOUAmount);
                    //if (pFlowCd == "EasyBetWallet") {
                    //    _GridView.Columns.Add(_Col_wEasyBetWalletRatioStr);
                    //} else if (pFlowCd == "EasyBetWallet_V3") { //2018-11-14 R#52752  SCM V3 
                    //    _GridView.Columns.Add(_Col_wEasyBetWalletRatioStr);
                    //} else if (pFlowCd == "SCMv3_EasyBet") {
                    //    _GridView.Columns.Add(_Col_wEasyBetWalletRatioStr);
                    //} else if (pFlowCd == "MTBWalletCashIn") {
                    //    _GridView.Columns.Add(_Col_wEasyBetWalletRatioStr);
                    //} else if (pFlowCd == "MTBEasyBetRequest") {
                    //    _GridView.Columns.Add(_Col_wEasyBetWalletRatioStr);
                    //}
                    break;
                case "COUNTERROLLING":
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wChipCode);
                    _GridView.Columns.Add(_Col_wRolling);
                    break;
                case "TELBEMPTYPAGE":
                    _GridView.Columns.Add(_Col_wCustomerID);
                    break;
                case "CUSTEXTERNALROLLAPPROVAL":
                    _GridView.Columns.Add(_Col_wCustomerCName);
                    break;
                case "FINANCIAL_CENTRE":
                    if (pDisplayModel == "FlowChipModel") {
                        _GridView.Columns.Add(_Col_wRefNo);
                        _GridView.Columns.Add(_Col_wCurrCode);
                        _GridView.Columns.Add(_Col_wCashChip);

                        break;
                    }

                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wTranType_Chip);
                    _GridView.Columns.Add(_Col_wCashChip);
                    break;
                case "CAPITALDEPOSIT":
                    _GridView.Columns.Add(_Col_wCurrCode);
                    //_GridView.Columns.Add(_Col_wRollTypeCode);
                    _GridView.Columns.Add(_Col_wCapitalDepositAmount);
                    break;
                case "PROPSCHIPTRANDTL":
                    _GridView.Columns.Add(_Col_wTranType_Chip);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wChipCode);
                    _GridView.Columns.Add(_Col_wAmount);
                    break;
                case "TELBAGENTWALLETTRANDTL":
                case "TELEBETWALLETTRANDTL"://2018-11-14 R#52752  SCM V3 
                    _GridView.Columns.Add(_Col_wCurrCode);
                    //fix bug 要像資金存入那樣... 如果點了金額 可以跳回去 20180412
                    // _GridView.Columns.Add(_Col_wAmount);
                    _GridView.Columns.Add(_Col_wEasyBetWalletAmount);
                    //原來的"金額(萬)" 要改為 "點數(萬)",加上佔比例 20180509
                    _GridView.Columns.Add(_Col_wEasyBetWalletRatioAmount);
                    //_GridView.Columns.Add(_Col_wEasyBetWalletRatio);
                    break;
                case "SCMV3TELBAPPROVALINFO":
                    _GridView.Columns.Add(_Col_CustCName);
                    _GridView.Columns.Add(_Col_CurrCode);
                    _GridView.Columns.Add(_Col_Amount);
                    //2019-03-19 電投去掉佔成
                    //_GridView.Columns.Add(_Col_TelbBPlayRatio);
                    ////2019-03-19  Mary問題PART8.docx->3.左上角出碼確認想有埋實際金額(包括電投&好E投確認)
                    _GridView.Columns.Add(_col_RealAmount);
                    break;
                case "MTBPOINTTOADMISSION":
                    _GridView.Columns.Add(_Col_CustCName);
                    _GridView.Columns.Add(_Col_CurrCode);
                    _GridView.Columns.Add(_Col_Amount);
                    //2019-03-19 電投去掉佔成
                    //   _GridView.Columns.Add(_Col_TelbBPlayRatio);
                    ////2019-03-19  Mary問題PART8.docx->3.左上角出碼確認想有埋實際金額(包括電投&好E投確認)
                    _GridView.Columns.Add(_col_RealAmount);
                    break;
            }

            return _GridView;
        }

        private async void LoadData(FlowModel fm) {
            IsBusy = true;
            try {
                /*OP#476 追蹤用 */
                LogFatal(
                        "\r\n" +
                        string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                        string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                        string.Concat("\r\n Process : ", "PopupFlowWindowViewModel LoadData IS START") +
                        "\r\n"
                    );

                /*OP#476 追蹤用 */
                if (fm == null)
                {
                    LogFatal(
                        "\r\n" +
                        string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                        string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +                        
                        string.Concat("\r\n Process : ", "PopupFlowWindowViewModel LoadData(FlowModel fm) IS NULL") +
                        "\r\n"
                    );
                }

                GetFlowSetRp _u = await __repository.GetFlowSetAsync(new GetFlowSetRt() { pFlowCd = fm.bFlowCd });

                /*OP#476 追蹤用 */
                if (_u == null || fm == null)
                {
                    
                    LogFatal(
                        "\r\n" +
                        string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                        string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                        string.Concat("\r\n Process : ", "PopupFlowWindowViewModel LoadData() _u IS NULL", _u == null, "fm IS NULL", fm == null) +
                        "\r\n"
                    );
                }

                await SetData(fm, _u);

            } finally {
                IsBusy = false;
            }
        }

        private async System.Threading.Tasks.Task SetData(FlowModel fm, GetFlowSetRp _u) {
            try {
                if (_u.wLst.Any()) {
                    _u.wLst = _u.wLst.OrderBy(o => o.wSeq).ToArray();
                    //Check Value
                    foreach (var item in _u.wLst) {
                        item.IsDisplay = true;
                        if (!string.IsNullOrEmpty(item.wCheckField)) {
                            int _tmpRunID = 0;
                            string[] _CheckValue = item.wCheckValue.Trim().Split(',');

                            foreach (var Checkitem in item.wCheckField.Split(',')) {
                                PropertyInfo propInfo = fm.GetType().GetProperty(Checkitem);
                                if (propInfo.GetValue(fm) == null) {
                                    item.IsDisplay = false;
                                } else {
                                    if (propInfo.GetValue(fm).ToString() != _CheckValue[_tmpRunID]) {
                                        item.IsDisplay = false;
                                    }
                                }
                                _tmpRunID++;
                            }
                        }
                    }


                    List<Tuple<string, GetFlowSetResult, Task<GetDataTableRp_Base>>> _tasklist = new List<Tuple<string, GetFlowSetResult, Task<GetDataTableRp_Base>>>();

                    foreach (var item in _u.wLst.Where(q => q.IsDisplay == true)) {

                        _tasklist.Add(new Tuple<string, GetFlowSetResult, Task<GetDataTableRp_Base>>(
                            "ALERT", item, __repository.GetFlowDataAsync(new GetFlowDataRt() {
                                pSqlCmd = item.wQueryForAlert,
                                pSqlParam = Get_SqlParam(fm, item).ToArray()
                            })
                            ));

                        _tasklist.Add(new Tuple<string, GetFlowSetResult, Task<GetDataTableRp_Base>>(
                            "DATA", item, __repository.GetFlowDataAsync(new GetFlowDataRt() {
                                pSqlCmd = item.wQuery,
                                pSqlParam = Get_SqlParam(fm, item).ToArray()
                            })
                            ));
                    }

                    await Task.WhenAll(_tasklist.Select(s => s.Item3));

                    foreach (var item in _tasklist) {

                        //Set Title
                        //OP#17393  好E投錢包記錄 Dtl界面左邊部分增加一個綜合借貸(未回M)
                        if ((item.Item2.wFlowCd == "EasyBetWallet" || item.Item2.wFlowCd == "EasyBetWallet_V3" || item.Item2.wFlowCd == "MTBWalletCashIn" || item.Item2.wFlowCd == "SCMv3_EasyBet" || item.Item2.wFlowCd == "MTBEasyBetRequest") && item.Item2.wFunctionCd == "MARKERDTLV2" && item.Item2.wParamField == "pAgentCodeIn") {
                            item.Item2.Title = Share.Utils.GetLangByKey("type" + item.Item2.wFunctionCd + "_Core") + Lang.txtUnReturnM;
                        } else if (item.Item2.wFlowCd == "SCMv3_APlay" && item.Item2.wFunctionCd == "FINANCIAL_CENTRE" && item.Item2.wCheckValue == "CHIPB_MARKER") {
                            //2019-05-16 OP#28265, [SCM] 電投出碼可以1次出碼, 兩種本金類型
                            if (item.Item2.wSeq == 4) {
                                //卡錢的綜合理財
                                item.Item2.Title = Share.Utils.GetLangByKey("type" + item.Item2.wFunctionCd + "_Core") + "(" + Lang.txtEasyBetTypeCash + ")";
                            } else if (item.Item2.wSeq == 6) {
                                //出M的綜合理財
                                item.Item2.Title = Share.Utils.GetLangByKey("type" + item.Item2.wFunctionCd + "_Core") + "(" + Lang.txtEasyBetTypeIOU + ")";
                            }

                        } else {
                            item.Item2.Title = Share.Utils.GetLangByKey("type" + item.Item2.wFunctionCd + "_Core");
                        }

                        GetDataTableRp_Base _Data = await item.Item3;

                        //Load Alert
                        if (item.Item1 == "ALERT") {
                            if (_Data.wData != null) {
                                if (_Data.wData.Rows[0]["wCount"].ToString() == "0") {
                                    item.Item2.wAlert = 'Y';
                                }
                            }
                        }

                        //Load Query
                        if (item.Item1 == "DATA") {
                            Set_DataModel(item.Item2, _Data, false);

                            item.Item2.DisplayView = GetGridView(item.Item2.wFunctionCd, item.Item2.wDisplayModel, item.Item2.wFlowCd);

                            //Set new btn
                            if (__FlowParam.bActionType == ActionType.INSERT) {
                                item.Item2.wCanNew = 'N';
                            }

                            //好E投錢包管理V3，如果已經被聯盟E城好E投出碼確認綁定了，不可以新增
                            if ((item.Item2.wFlowCd == "EasyBetWallet_V3" || item.Item2.wFlowCd == "MTBWalletCashIn") && __FlowParam.pTelebetTranDtlRowID > 0 && item.Item2.wCanNew == 'Y') {//好E投錢包管理V3，如果已經
                                item.Item2.wCanNew = 'N';
                            }
                        }

                    }

                    UcFlowVM.FlowSetData = new ObservableCollection<GetFlowSetResult>(_u.wLst.Where(q => q.IsDisplay == true));

                    // Telebet Flow auto jump to some page.
                    Messenger.Default.Send(new TelebetDataMessage {
                        FlowCd = fm.bFlowCd,
                        TelbCreditType = fm.pTelbCreditType,
                        TelbNotifyAgent = fm.pTelbNotifyAgent,
                        TelebetRowID = fm.pTelebetRowID,
                        SessionID = fm.pSessionID,
                        TelbSessionID = fm.pTelbSessionID
                    });

                }
            } catch (Exception _ex) {

                throw _ex;
            }
        }

        private async void OnFlowMessage(FlowMessage pMessage) {

            /* 
            Step 0 Change FlowParam
            Step 1 Get Current Seq
            Step 2 Find Next Seq (Check Case to skip Step)
            Step 3 Load Data for New
            Step 4 Call Next Seq Module            

            if no next, Call Current and mark it edit.
            */

            GetFlowSetResult _Curfs = UcFlowVM.FlowSetData.Where(q => q.wFunctionCd == pMessage.pFlowModel.bFunctionCd).FirstOrDefault();

            // Only Change First Seq
            if (_Curfs.wSeq == 1) {
                __FlowParam = pMessage.pFlowModel;

                //Reload when first change
                GetFlowSetRp _u = await __repository.GetFlowSetAsync(new GetFlowSetRt() { pFlowCd = __FlowParam.bFlowCd });
                await SetData(__FlowParam, _u);
            } else if (_Curfs.wSeq == 2 && _Curfs.wFlowCd == "TelebetB") {
                __FlowParam.pCapitalType = pMessage.pFlowModel.pCapitalType;
                __FlowParam.pCapLimit = pMessage.pFlowModel.pCapLimit;

                //Reload when first change
                GetFlowSetRp _u = await __repository.GetFlowSetAsync(new GetFlowSetRt() { pFlowCd = __FlowParam.bFlowCd });
                await SetData(__FlowParam, _u);
            } else if (_Curfs.wSeq == 2 && _Curfs.wFlowCd == "SCMv3_BPlay") {
                __FlowParam.pBPlayRefNo = pMessage.pFlowModel.pBPlayRefNo;
                __FlowParam.pCapitalType = pMessage.pFlowModel.pCapitalType;
                __FlowParam.pCapLimit = pMessage.pFlowModel.pCapLimit;
                __FlowParam.pBPlayRollSource = pMessage.pFlowModel.pBPlayRollSource;
                __FlowParam.pRateType = pMessage.pFlowModel.pRateType;

                GetFlowSetRp _u = await __repository.GetFlowSetAsync(new GetFlowSetRt() { pFlowCd = __FlowParam.bFlowCd });
                await SetData(__FlowParam, _u);
            }

            // Step 2
            GetFlowSetResult _Nextfs = null;

            // Refresh Only
            if (pMessage.pIsRefresh) {
                _Nextfs = _Curfs;
            }

            int _NextSeq = pMessage.pSpNextSeq ?? (_Curfs.wNextStep ?? _Curfs.wSeq + 1);
            while (_Nextfs == null) {

                //Stop when page and Insert
                var _tmpNextfs = UcFlowVM.FlowSetData.Where(q => q.wSeq >= _NextSeq && q.wCanNew == 'Y');
                if (_tmpNextfs.Any()) {

                    if (_tmpNextfs.Where(q => q.IsDisplay == true).Any()) {
                        _Nextfs = _tmpNextfs.OrderBy(o => o.wSeq).FirstOrDefault();
                    }

                    _NextSeq = _NextSeq + 1;
                } else {
                    //if no next, Call Current and mark it edit.
                    _Nextfs = _Curfs;
                }
            }

            bool _IsInsert = (_Nextfs != _Curfs || pMessage.pFlowModel.pMustInset);

            //Step 3
            GetDataTableRp_Base _FlowData = await __repository.GetFlowDataAsync(new GetFlowDataRt() {
                pSqlCmd = _IsInsert ? _Nextfs.wQueryForNew : _Nextfs.wQuery,
                pSqlParam = Get_SqlParam(__FlowParam, _Nextfs).ToArray()
            });

            Set_DataModel(_Nextfs, _FlowData, _IsInsert);

            //Setp 4
            if (_NextSeq == 999) {
                CloseCommand();
            } else {
                Create_NewView(_Nextfs.DataSet.FirstOrDefault(), _Nextfs, _IsInsert ? ActionType.INSERT : ActionType.EDIT);
            }


        }

        private List<SqlParamModel> Get_SqlParam(FlowModel fm, GetFlowSetResult item) {
            List<SqlParamModel> _RtnModel = new List<SqlParamModel>();

            int _tmpRunID = 0;
            string[] _ValueField = item.wValueField.Trim().Split(',');

            foreach (var ParamField in item.wParamField.Trim().Split(',')) {

                PropertyInfo propInfo = fm.GetType().GetProperty(_ValueField[_tmpRunID]);

                _RtnModel.Add(new SqlParamModel() { pParamName = "@" + ParamField, pValue = propInfo.GetValue(fm) ?? "", pSqlDbType = GetDbType(ParamField), pSize = GetSize((propInfo.GetValue(fm) ?? "").ToString()) });

                _tmpRunID++;
            }

            return _RtnModel;
        }

        private void Set_DataModel(GetFlowSetResult _Nextfs, GetDataTableRp_Base _FlowData, bool IsNew) {
            //wDisplayModel 一定放係BASE
            try {
                Type _type = Type.GetType((IsNew ? _Nextfs.wParamInModel : _Nextfs.wDisplayModel) + "," +
                     (IsNew ? Assembly.LoadFrom(SysInfo.ApplicationPath + _Nextfs.wParamInDllName) : Assembly.LoadFrom(SysInfo.ApplicationPath + @"RollsMary.Base.dll")));

                var columnNames = _FlowData.wData.Columns.Cast<DataColumn>()
                    .Select(c => c.ColumnName)
                    .ToList();

                var properties = _type.GetProperties();

                //Set Model
                _Nextfs.DataSet = new List<object>(_FlowData.wData.AsEnumerable().Select(row => {
                    var objT = Activator.CreateInstance(_type);

                    foreach (var pro in properties) {
                        if (columnNames.Contains(pro.Name)) {
                            if (row[pro.Name] != DBNull.Value) {
                                pro.SetValue(objT, row[pro.Name]);
                            }
                        } else if (pro.Name == "bFunctionCd") {
                            pro.SetValue(objT, _Nextfs.wFunctionCd);
                        }
                    }

                    return objT;
                }).ToList());
            } catch (Exception _ex) {

                throw _ex;
            }
        }

        private void Create_NewView(object pModelData, GetFlowSetResult _Nextfs, ActionType pActionType) {
            //Set BaseCore
            BaseCore _view = null;
            Type _viewtype = Type.GetType(_Nextfs.wNamespace + "," + Assembly.LoadFrom(SysInfo.ApplicationPath + _Nextfs.wDllName));
            _view = (BaseCore)Activator.CreateInstance(_viewtype);

            //Set Param ModelBase
            ModelBase _paramIn = null;
            Type _paramIntype = Type.GetType(_Nextfs.wParamInModel + "," + Assembly.LoadFrom(SysInfo.ApplicationPath + _Nextfs.wParamInDllName));
            _paramIn = (ModelBase)Activator.CreateInstance(_paramIntype);

            //Set Param Out ModelBase
            Type _paramOuttype = null;
            if (pActionType == ActionType.INSERT) {
                _paramOuttype = Type.GetType(_Nextfs.wParamInModel + "," + Assembly.LoadFrom(SysInfo.ApplicationPath + _Nextfs.wParamInDllName));
            } else {
                _paramOuttype = Type.GetType(_Nextfs.wDisplayModel + "," + Assembly.LoadFrom(SysInfo.ApplicationPath + @"RollsMary.Base.dll"));
            }

            //Fill Value to ParamIn
            foreach (string item in _Nextfs.wParamInField.Trim().Split(',')) {
                string[] _subitem = item.Split('=');

                PropertyInfo _ParamIn_propInfo = _paramIntype.GetProperty(_subitem[0]);
                PropertyInfo _ParamOut_propInfo = _paramOuttype.GetProperty(_subitem[1]);

                if (_ParamIn_propInfo != null && _ParamOut_propInfo != null) {
                    _ParamIn_propInfo.SetValue(_paramIn, _ParamOut_propInfo.GetValue(pModelData, null));
                }
            }

            //For Action Type
            PropertyInfo _ParamIn_propInfo_ActionType = _paramIntype.GetProperty("bActionType");
            _ParamIn_propInfo_ActionType.SetValue(_paramIn, pActionType);

            //For FlowCd
            PropertyInfo _ParamIn_propInfo_FlowCd = _paramIntype.GetProperty("bFlowCd");
            _ParamIn_propInfo_FlowCd.SetValue(_paramIn, __FlowParam.bFlowCd);

            PopupBindingMessage _m = new PopupBindingMessage() {
                pView = _view,
                pWindow = ParentWindow,
                pFlowParam = __FlowParam,
                pParam = _paramIn,
                IsPopupButton = true,
                pActionType = pActionType
            };

            Set_CurrentView(_m);
        }

        private void Set_CurrentView(PopupBindingMessage m) {
            CurrentView = m.pView;
            ((ViewModelBase)m.pView.DataContext).PageActionType = m.pActionType;
            ((ViewModelBase)m.pView.DataContext).IsFlow = true;
            ((ViewModelBase)m.pView.DataContext).IsPopup = true;
            ((ViewModelBase)m.pView.DataContext).ParentWindow = m.pWindow;
            ((ViewModelBase)m.pView.DataContext).ParamIn = m.pParam;
            ((ViewModelBase)m.pView.DataContext).FlowCd = m.pFlowParam.bFlowCd;
            //((ViewModelBase)m.pView.DataContext).PopupAuthorized(m.pAuthorized);
            ((ViewModelBase)m.pView.DataContext).Preload();
            //PageTitle = ((ViewModelBase)m.pView.DataContext).ModuleTitle;
            ReBindingView();

            /*OP#476 追蹤用 */
            LogFatal(
                    "\r\n" +
                    string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                    string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                    string.Concat("\r\n flowCd : ", m.pFlowParam.bFlowCd) +
                    string.Concat("\r\n Process : ", "PopupFlowWindowViewModel Set_CurrentView() m.pFlowParam.bFlowCd") +
                    "\r\n"
                );

            LoadData(m.pFlowParam);


            /*OP#476 追蹤用 */
            if (m.pParam == null)
            {
                LogFatal(
                    "\r\n" +
                    string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                    string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                    string.Concat("\r\n flowCd : ", m.pFlowParam.bFlowCd) +
                    string.Concat("\r\n Process : ", "PopupFlowWindowViewModel Set_CurrentView() m.pParam IS NULL") +
                    "\r\n"
                );
            }
        }

        private void CloseCommand() {
            ParentWindow.DialogResult = true;
            Messenger.Default.Unregister<FlowMessage>(this, OnFlowMessage);
        }

        private void OnTelbWalletTranToFlowModelMessage(TelbWalletTranToFlowModelMessage message) {
            FlowModel _fm = message.pFlowModel;
            LoadData(_fm);
        }

        #endregion private functions

        #region Event

        private void __UcFlowVM_ViewChange(object sender, EventArgs e, bool IsNew) {

            GetFlowSetResult _Nextfs = null;
            if (IsNew) {
                _Nextfs = ((GetFlowSetResult)sender);

                GetDataTableRp_Base _FlowData = __repository.GetFlowData(new GetFlowDataRt() {
                    pSqlCmd = _Nextfs.wQueryForNew,
                    pSqlParam = Get_SqlParam(__FlowParam, _Nextfs).ToArray()
                });

                GetFlowSetResult _tmpNextfs = new GetFlowSetResult() {
                    wParamInModel = _Nextfs.wParamInModel,
                    wDisplayModel = _Nextfs.wDisplayModel,
                    wParamInDllName = _Nextfs.wParamInDllName,
                    wFunctionCd = _Nextfs.wFunctionCd
                };

                _tmpNextfs.DataSet = null;
                Set_DataModel(_tmpNextfs, _FlowData, true);

                Create_NewView(_tmpNextfs.DataSet.FirstOrDefault(), _Nextfs, ActionType.INSERT);

            } else {
                _Nextfs = UcFlowVM.FlowSetData.Where(q => q.wFunctionCd == ((ModelBase)sender).bFunctionCd && q.wDisplayModel == sender.GetType().FullName).FirstOrDefault();

                Create_NewView(sender, _Nextfs, ActionType.EDIT);
            }
        }

        #endregion


        private SqlDbType GetDbType(string pParamField) {
            SqlDbType _rtnType = SqlDbType.NVarChar;
            switch (pParamField) {
                case "pBPlayRefNo":
                    _rtnType = SqlDbType.VarChar;
                    break;
                case "pTelebetRowID":
                case "pCustExternalRollRowID":
                case "pCustExternalRollDtlRowID":
                case "pTelebetTranRowID":
                case "pTelebetTranDtlRowID":
                case "pCustomerRid":
                case "pPropsChipRowID":
                case "pTelebetWalletRowID":
                    _rtnType = SqlDbType.BigInt;
                    break;
            }
            return _rtnType;
        }

        private int GetSize(string pParamValue) {
            return pParamValue.Length;
        }
    }
}
