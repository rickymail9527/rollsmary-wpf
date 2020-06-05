using DevExpress.Xpf.Grid;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.SystemClass;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;


namespace RollsMary.Base.ViewModel {

    public partial class ViewModelBase : GalaSoft.MvvmLight.ViewModelBase, IDisposable {

        #region Declare ICommand

        private ICommand _ResetCommand;
        private ICommand _SearchCommand;
        private ICommand _AddCommand;
        private ICommand _SaveCommand;
        private ICommand _SavePrintCommand;
        private ICommand _DelCommand;
        private ICommand _PrintCommand;
        private ICommand _PreviewCommand;
        private ICommand _ExportCommand;
        private ICommand _ApproveCommand;
        private ICommand _SMSCommand;
        private ICommand _Ext1Command;
        private ICommand _Ext2Command;
        private ICommand _Ext3Command;
        private ICommand _Ext4Command;
        private ICommand _Ext5Command;
        private ICommand _CloseCommand;

        #endregion Declare ICommand

        #region Declare CanExecute Value

        private bool _Enable_ResetCommand = true;
        private bool _Enable_SearchCommand = true;
        private bool _Enable_AddCommand = true;
        private bool _Enable_SaveCommand = true;
        private bool _Enable_SavePrintCommand = true;
        private bool _Enable_DelCommand = true;
        private bool _Enable_PrintCommand = true;
        private bool _Enable_PreviewCommand = true;
        private bool _Enable_ExportCommand = true;
        private bool _Enable_ApproveCommand = true;
        private bool _Enable_SMSCommand = true;
        private bool _Enable_Ext1Command = true;
        private bool _Enable_Ext2Command = true;
        private bool _Enable_Ext3Command = true;
        private bool _Enable_Ext4Command = true;
        private bool _Enable_Ext5Command = true;
        private bool _Enable_CloseCommand = true;

        #endregion Declare CanExecute Value

        private object _CommandParam;


        #region RelayCommand

        private ICommand rcResetCommand {
            get {
                if (_ResetCommand == null) {
                    _ResetCommand = new RelayCommand<object>((param) => Base_ResetCommand(param));
                }
                return _ResetCommand;
            }
        }

        private ICommand rcSearchCommand {
            get {
                if (_SearchCommand == null) {
                    _SearchCommand = new RelayCommand<object>((param) => Base_SearchCommand(param));
                }
                return _SearchCommand;
            }
        }

        private ICommand rcAddCommand {
            get {
                if (_AddCommand == null) {
                    _AddCommand = new RelayCommand<object>((param) => Base_AddCommand(param));
                }
                return _AddCommand;
            }
        }

        private ICommand rcSaveCommand {
            get {
                if (_SaveCommand == null) {
                    _SaveCommand = new RelayCommand<object>((param) => Base_SaveCommand(param));
                }
                return _SaveCommand;
            }
        }

        private ICommand rcSavePrintCommand {
            get {
                if (_SavePrintCommand == null) {
                    _SavePrintCommand = new RelayCommand<object>((param) => Base_SavePrintCommand(param));
                }
                return _SavePrintCommand;
            }
        }

        private ICommand rcDelCommand {
            get {
                if (_DelCommand == null) {
                    _DelCommand = new RelayCommand<object>((param) => Base_DelCommand(param));
                }
                return _DelCommand;
            }
        }

        private ICommand rcPrintCommand {
            get {
                if (_PrintCommand == null) {
                    _PrintCommand = new RelayCommand<object>((param) => Base_PrintCommand(param));
                }
                return _PrintCommand;
            }
        }

        private ICommand rcPreviewCommand {
            get {
                if (_PreviewCommand == null) {
                    _PreviewCommand = new RelayCommand<object>((param) => Base_PreviewCommand(param));
                }
                return _PreviewCommand;
            }
        }

        private ICommand rcExportCommand {
            get {
                if (_ExportCommand == null) {
                    _ExportCommand = new RelayCommand<object>((param) => Base_ExportCommand(param));
                }
                return _ExportCommand;
            }
        }

        private ICommand rcApproveCommand {
            get {
                if (_ApproveCommand == null) {
                    _ApproveCommand = new RelayCommand<object>((param) => Base_ApproveCommand(param));
                }
                return _ApproveCommand;
            }
        }

        private ICommand rcSMSCommand {
            get {
                if (_SMSCommand == null) {
                    _SMSCommand = new RelayCommand<object>((param) => Base_SMSCommand(param));
                }
                return _SMSCommand;
            }
        }

        private ICommand rcExt1Command {
            get {
                if (_Ext1Command == null) {
                    _Ext1Command = new RelayCommand<object>((param) => Base_Ext1Command(param));
                }
                return _Ext1Command;
            }
        }

        private ICommand rcExt2Command {
            get {
                if (_Ext2Command == null) {
                    _Ext2Command = new RelayCommand<object>((param) => Base_Ext2Command(param));
                }
                return _Ext2Command;
            }
        }

        private ICommand rcExt3Command {
            get {
                if (_Ext3Command == null) {
                    _Ext3Command = new RelayCommand<object>((param) => Base_Ext3Command(param));
                }
                return _Ext3Command;
            }
        }

        private ICommand rcExt4Command {
            get {
                if (_Ext4Command == null) {
                    _Ext4Command = new RelayCommand<object>((param) => Base_Ext4Command(param));
                }
                return _Ext4Command;
            }
        }

        private ICommand rcExt5Command {
            get {
                if (_Ext5Command == null) {
                    _Ext5Command = new RelayCommand<object>((param) => Base_Ext5Command(param));
                }
                return _Ext5Command;
            }
        }

        private ICommand rcCloseCommand {
            get {
                if (_CloseCommand == null) {
                    _CloseCommand = new RelayCommand<object>((param) => Base_CloseCommand(param));
                }
                return _CloseCommand;
            }
        }



        #endregion RelayCommand

        #region Command

        public void ReinitializeCommandBarState() {
            Messenger.Default.Send(new ReinitializeCommandStateMessage {
                pTypeKey = TypeKey
            });
        }

        private void Base_ResetCommand(object param) {
            if (CheckCommand_Enable(CommandLst.ResetCommand)) {
                if (Before_ResetCommand()) {
                    //PopUp_Check(Action_CheckingType.ActionCode, SysInfo.CommandTypeLst.GetActionType(CommandLst.ResetCommand), CommandLst.ResetCommand);
                    Run_Command(CommandLst.ResetCommand);
                }
            }
        }

        private void Base_SearchCommand(object param) {
            if (CheckCommand_Enable(CommandLst.SearchCommand)) {
                if (Before_SearchCommand()) {
                    PopUp_Check(Action_CheckingType.ActionCode, SysInfo.CommandTypeLst.GetActionType(CommandLst.SearchCommand), CommandLst.SearchCommand);
                    //Run_Command(CommandLst.SearchCommand);
                }
            }
        }

        private void Base_AddCommand(object param) {
            if (CheckCommand_Enable(CommandLst.AddCommand)) {
                if (Before_AddCommand()) {
                    PopUp_Check(Action_CheckingType.ActionCode, SysInfo.CommandTypeLst.GetActionType(CommandLst.AddCommand), CommandLst.AddCommand);
                }
            }
        }

        private void Base_SaveCommand(object param) {
            if (CheckCommand_Enable(CommandLst.SaveCommand)) {
                if (Before_SaveCommand()) {
                    PopUp_Check(Action_CheckingType.ActionCode, SysInfo.CommandTypeLst.GetActionType(CommandLst.SaveCommand), CommandLst.SaveCommand);
                }
            }
        }

        private void Base_SavePrintCommand(object param) {
            if (CheckCommand_Enable(CommandLst.SavePrintCommand)) {
                if (Before_SavePrintCommand()) {
                    PopUp_Check(Action_CheckingType.ActionCode, SysInfo.CommandTypeLst.GetActionType(CommandLst.SavePrintCommand), CommandLst.SavePrintCommand);
                }
            }
        }

        private void Base_DelCommand(object param) {
            if (CheckCommand_Enable(CommandLst.DelCommand)) {
                if (Before_DelCommand()) {
                    PopUp_Check(Action_CheckingType.ActionCode, SysInfo.CommandTypeLst.GetActionType(CommandLst.DelCommand), CommandLst.DelCommand);
                }
            }
        }

        private void Base_PrintCommand(object param) {
            if (CheckCommand_Enable(CommandLst.PrintCommand)) {
                if (Before_PrintCommand()) {
                    PopUp_Check(Action_CheckingType.ActionCode, SysInfo.CommandTypeLst.GetActionType(CommandLst.PrintCommand), CommandLst.PrintCommand);
                }
            }
        }

        private void Base_PreviewCommand(object param) {
            if (CheckCommand_Enable(CommandLst.PreviewCommand)) {
                if (Before_PreviewCommand()) {
                    PopUp_Check(Action_CheckingType.ActionCode, SysInfo.CommandTypeLst.GetActionType(CommandLst.PreviewCommand), CommandLst.PreviewCommand);
                }
            }
        }

        private void Base_ExportCommand(object param) {
            if (CheckCommand_Enable(CommandLst.ExportCommand)) {
                if (Before_ExportCommand()) {
                    PopUp_Check(Action_CheckingType.ActionCode, SysInfo.CommandTypeLst.GetActionType(CommandLst.ExportCommand), CommandLst.ExportCommand);
                }
            }
        }

        private void Base_ApproveCommand(object param) {
            if (CheckCommand_Enable(CommandLst.ApproveCommand)) {
                if (Before_ApproveCommand()) {
                    PopUp_Check(Action_CheckingType.ActionCode, SysInfo.CommandTypeLst.GetActionType(CommandLst.ApproveCommand), CommandLst.ApproveCommand);
                }
            }
        }

        private void Base_SMSCommand(object param) {
            if (CheckCommand_Enable(CommandLst.SMSCommand)) {
                if (Before_SMSCommand()) {
                    PopUp_Check(Action_CheckingType.ActionCode, SysInfo.CommandTypeLst.GetActionType(CommandLst.SMSCommand), CommandLst.SMSCommand);
                }
            }
        }

        private void Base_Ext1Command(object param) {
            if (CheckCommand_Enable(CommandLst.Ext1Command)) {
                if (Before_Ext1Command()) {
                    PopUp_Check(Action_CheckingType.ActionCode, Ext1ActionType, CommandLst.Ext1Command);
                }
            }
        }

        private void Base_Ext2Command(object param) {
            if (CheckCommand_Enable(CommandLst.Ext2Command)) {
                if (Before_Ext2Command()) {
                    PopUp_Check(Action_CheckingType.ActionCode, Ext2ActionType, CommandLst.Ext2Command);
                }
            }
        }

        private void Base_Ext3Command(object param) {
            if (CheckCommand_Enable(CommandLst.Ext3Command)) {
                if (Before_Ext3Command()) {
                    PopUp_Check(Action_CheckingType.ActionCode, Ext3ActionType, CommandLst.Ext3Command);
                }
            }
        }

        private void Base_Ext4Command(object param) {
            if (CheckCommand_Enable(CommandLst.Ext4Command)) {
                if (Before_Ext4Command()) {
                    PopUp_Check(Action_CheckingType.ActionCode, Ext4ActionType, CommandLst.Ext4Command);
                }
            }
        }

        private void Base_Ext5Command(object param) {
            if (CheckCommand_Enable(CommandLst.Ext5Command)) {
                if (Before_Ext5Command()) {
                    PopUp_Check(Action_CheckingType.ActionCode, Ext5ActionType, CommandLst.Ext5Command);
                }
            }
        }

        private void Base_CloseCommand(object param) {
            if (Before_CloseCommand()) {
                Run_Command(CommandLst.CloseCommand);
                //PopUp_Check(Action_CheckingType.ActionCode, "CLOSE", CommandLst.CloseCommand);
            }
        }

        private void Base_ListViewExportCommand(object param) {
            if (Before_ListViewExportCommand()) {
                _CommandParam = param;
                PopUp_Check(Action_CheckingType.ActionCode, SysInfo.CommandTypeLst.GetActionType(CommandLst.ExportCommand), CommandLst.ListViewExportCommand);
            }
        }

        private void Base_ListViewExportAllCommand(object param) {
            if (Before_ListViewExportAllCommand()) {
                _CommandParam = param;
                PopUp_Check(Action_CheckingType.ActionCode, SysInfo.CommandTypeLst.GetActionType(CommandLst.ExportCommand), CommandLst.ListViewExportAllCommand);
            }
        }




        #endregion Command

        /*Command for Override
         * Before will trigger before all checking
         *
         * Run will trigger after checking
        */

        #region Override Before Command

        public virtual bool Before_ResetCommand() {
            return true;
        }

        public virtual bool Before_SearchCommand() {
            return true;
        }

        public virtual bool Before_AddCommand() {
            return true;
        }

        public virtual bool Before_SaveCommand() {
            return true;
        }

        public virtual bool Before_SavePrintCommand() {
            return true;
        }

        public virtual bool Before_DelCommand() {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                return false;
            }
            return true;
        }

        public virtual bool Before_PrintCommand() {
            return true;
        }

        public virtual bool Before_PreviewCommand() {
            return true;
        }

        public virtual bool Before_ExportCommand() {
            return true;
        }

        public virtual bool Before_ApproveCommand() {
            return true;
        }

        public virtual bool Before_SMSCommand() {
            return true;
        }

        public virtual bool Before_Ext1Command() {
            return true;
        }

        public virtual bool Before_Ext2Command() {
            return true;
        }

        public virtual bool Before_Ext3Command() {
            return true;
        }

        public virtual bool Before_Ext4Command() {
            return true;
        }

        public virtual bool Before_Ext5Command() {
            return true;
        }

        public virtual bool Before_CloseCommand() {

            if (IsDirty) {
                if (MessageBox.Show(Lang.global_MsgAskConfirmSave, Lang.global_txtAskConfirm, MessageBoxButton.YesNo) == MessageBoxResult.Yes) {
                    return false;
                }
            }
            return true;
        }

        public virtual bool Before_ListViewExportCommand() {
            return true;
        }

        public virtual bool Before_ListViewExportAllCommand() {
            return true;
        }


        #endregion Override Before Command

        #region Override Command

        public virtual void Run_ResetCommand() {
        }

        public virtual void Run_SearchCommand() {
        }

        public virtual void Run_AddCommand() {
        }

        public virtual void Run_SaveCommand() {
            IsDirty = false;
        }

        public virtual void Run_SavePrintCommand() {
        }

        public virtual void Run_DelCommand() {
        }

        public virtual void Run_PrintCommand() {
        }

        public virtual void Run_PreviewCommand() {
        }

        public virtual void Run_ExportCommand() {
        }

        public virtual void Run_ApproveCommand() {
        }

        public virtual void Run_SMSCommand() {
        }

        public virtual void Run_Ext1Command() {
        }

        public virtual void Run_Ext2Command() {
        }

        public virtual void Run_Ext3Command() {
        }

        public virtual void Run_Ext4Command() {
        }

        public virtual void Run_Ext5Command() {
        }

        public virtual void Run_CloseCommand() {
            Run_CloseCommand(PopupResultType.Cancel);
        }

        public virtual void Run_CloseCommand(bool pResult) {
            Run_CloseCommand(pResult ? PopupResultType.Success : PopupResultType.Error);
        }

        public virtual void Run_CloseCommand(PopupResultType pResult) {
            if (!IsFlow) {
                if (IsPopup) {
                    PopupClose(pResult == PopupResultType.Success);
                } else {

                    if (NavigationItemList.Count() > 1) {

                        Cleanup();
                        NavigationItemModel _nim = NavigationItemList[NavigationItemList.Count - 2];
                        Messenger.Default.Send(new Base.Model.FunctionMessage {
                            pNamespace = _nim.TargetNamespace,
                            pLibraryName = _nim.TargetLibraryName,
                            pMenuFunctionCd = _nim.MenuFunctionCd,
                            pPassBackKey = ParentTypeKey,
                            pReturnMsg = new PopupReturnMessage() {
                                pFunctionCd = FunctionCd,
                                pResult = pResult,
                                pResultModel = ParamOut
                            }
                        });

                    }
                }
            }
        }


        public virtual void Run_ListViewExportCommand(object pListView) {
            try {
                if (pListView == null && _CommandParam != null) 
                    pListView = _CommandParam;

                if (pListView != null) {
                    ListView _listView = pListView as ListView;
                    if (_listView == null) {
                        ListViewEx _listViewEx = pListView as ListViewEx;
                        _listView = _listViewEx as ListView;
                    }

                    List<object> _listSource = new List<object>();
                    IList _list1 = _listView.ItemsSource as IList;
                    if (_list1 != null) {
                        foreach (object item in _list1) {
                            _listSource.Add(item);
                        }
                    } else {
                        //用到 GroupStyle, CollectionViewSource時的處理.
                        ListCollectionView _listCollect = _listView.ItemsSource as ListCollectionView;
                        if (_listCollect != null && _listCollect.Count > 0) {
                            _listSource = _listCollect.Cast<object>().ToList();
                        }
                    }

                    if (pListView is ListViewEx || pListView is ListView) {
                        if (_listSource.Count > 0) {
                            Share.Helper.Report.ExportToExcel.ExportFromListView<object>(_listView, _listSource);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception _ex) {

                throw;
            }

        }

        public virtual void Run_ListViewExportAllCommand(object pListView) {
            try {
                if (pListView == null && _CommandParam != null) 
                    pListView = _CommandParam;

                if (pListView != null) {
                    ListView _listView = pListView as ListView;

                    List<object> _listSource = new List<object>();
                    IList _list1 = _listView.ItemsSource as IList;
                    if (_list1 != null) {
                        foreach (object item in _list1) {
                            _listSource.Add(item);
                        }
                    }

                    if (pListView is ListView) {
                        if (_listSource.Count > 0) {
                            Share.Helper.Report.ExportToExcel.ExportFromListView<object>(_listView, _listSource);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception _ex) {

                throw;
            }
        }

        public virtual void Run_DataGridViewExportCommand(object pDataGridView) {
            try {
                DataGrid _listView = pDataGridView as DataGrid;


                List<object> _listSource = new List<object>();
                IList _list1 = _listView.ItemsSource as IList;
                if (_list1 != null) {
                    foreach (object item in _list1) {
                        _listSource.Add(item);
                    }
                }

                if (pDataGridView is DataGrid) {
                    if (_listSource.Count > 0) {
                        Share.Helper.Report.ExportToExcel.ExportFromDataGridView<object>(_listView, _listSource);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
            } catch (Exception _ex) {

                throw;
            }
        }

        public virtual void Run_GridControlExportCommand(object pListView) {
            try {
                GridControl _listView = pListView as GridControl;

                List<object> _listSource = new List<object>();
                IList _list1 = _listView.ItemsSource as IList;
                if (_list1 != null) {
                    foreach (object item in _list1) {
                        _listSource.Add(item);
                    }
                }

                if (pListView is GridControl) {
                    if (_listSource.Count > 0) {
                        ExportFromGridControl<object>(_listView, _listSource);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
            } catch (Exception _ex) {

                throw;
            }

        }

        #endregion Override Command

        public ICommand Binding_RelayCommand(CommandLst pCommand) {
            switch (pCommand) {
                case CommandLst.ResetCommand:
                    return rcResetCommand;

                case CommandLst.SearchCommand:
                    return rcSearchCommand;

                case CommandLst.AddCommand:
                    return rcAddCommand;

                case CommandLst.SaveCommand:
                    return rcSaveCommand;

                case CommandLst.SavePrintCommand:
                    return rcSavePrintCommand;

                case CommandLst.DelCommand:
                    return rcDelCommand;

                case CommandLst.PrintCommand:
                    return rcPrintCommand;

                case CommandLst.PreviewCommand:
                    return rcPreviewCommand;

                case CommandLst.ExportCommand:
                    return rcExportCommand;

                case CommandLst.ApproveCommand:
                    return rcApproveCommand;

                case CommandLst.SMSCommand:
                    return rcSMSCommand;

                case CommandLst.Ext1Command:
                    return rcExt1Command;

                case CommandLst.Ext2Command:
                    return rcExt2Command;

                case CommandLst.Ext3Command:
                    return rcExt3Command;

                case CommandLst.Ext4Command:
                    return rcExt4Command;

                case CommandLst.Ext5Command:
                    return rcExt5Command;

                case CommandLst.CloseCommand:
                    return rcCloseCommand;

                default:
                    return null;
            }
        }

        public bool CheckCommand_Enable(CommandLst pCommand) {
            switch (pCommand) {
                case CommandLst.ResetCommand:
                    return _Enable_ResetCommand;

                case CommandLst.SearchCommand:
                    return _Enable_SearchCommand;

                case CommandLst.AddCommand:
                    return _Enable_AddCommand;

                case CommandLst.SaveCommand:
                    return _Enable_SaveCommand;

                case CommandLst.SavePrintCommand:
                    return _Enable_SavePrintCommand;

                case CommandLst.DelCommand:
                    return _Enable_DelCommand;

                case CommandLst.PrintCommand:
                    return _Enable_PrintCommand;

                case CommandLst.PreviewCommand:
                    return _Enable_PreviewCommand;

                case CommandLst.ExportCommand:
                    return _Enable_ExportCommand;

                case CommandLst.ApproveCommand:
                    return _Enable_ApproveCommand;

                case CommandLst.SMSCommand:
                    return _Enable_SMSCommand;

                case CommandLst.Ext1Command:
                    return _Enable_Ext1Command;

                case CommandLst.Ext2Command:
                    return _Enable_Ext2Command;

                case CommandLst.Ext3Command:
                    return _Enable_Ext3Command;

                case CommandLst.Ext4Command:
                    return _Enable_Ext4Command;

                case CommandLst.Ext5Command:
                    return _Enable_Ext5Command;

                case CommandLst.CloseCommand:
                    return _Enable_CloseCommand;

                default:
                    return false;
            }
        }

        public void Set_CommandEnable() {
            foreach (CommandLst command in Enum.GetValues(typeof(CommandLst))) {
                Set_CommandEnable(command, true, false);
            }
        }


        public void Set_CommandEnable(CommandLst pCommand, bool IsEnable, bool ByPassCheck = true) {
            //Do Checking
            if (!ByPassCheck) {

                string _CheckAction = SysInfo.CommandTypeLst.GetActionType(pCommand);

                switch (pCommand) {
                    case CommandLst.Ext1Command:
                        _CheckAction = Ext1ActionType;
                        break;
                    case CommandLst.Ext2Command:
                        _CheckAction = Ext2ActionType;
                        break;
                    case CommandLst.Ext3Command:
                        _CheckAction = Ext3ActionType;
                        break;
                    case CommandLst.Ext4Command:
                        _CheckAction = Ext4ActionType;
                        break;
                    case CommandLst.Ext5Command:
                        _CheckAction = Ext5ActionType;
                        break;
                }

                //special handle for more than on function code in one view model
                if (FunctionCd == "ALLPASS_INCODE") {
                    IsEnable = true;
                } else if (LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == FunctionCd && q.wActionType == _CheckAction && q.wActionType != "MENU").Any()) {
                    IsEnable = LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == FunctionCd && q.wActionType == _CheckAction && q.wActionType != "MENU").FirstOrDefault().wStatus == 'A';
                } else {
                    IsEnable = false;
                }
            }

            switch (pCommand) {
                case CommandLst.ResetCommand:
                    _Enable_ResetCommand = IsEnable;
                    break;

                case CommandLst.SearchCommand:
                    _Enable_SearchCommand = IsEnable;
                    break;

                case CommandLst.AddCommand:
                    _Enable_AddCommand = IsEnable;
                    break;

                case CommandLst.SaveCommand:
                    _Enable_SaveCommand = IsEnable;
                    break;

                case CommandLst.SavePrintCommand:
                    _Enable_SavePrintCommand = IsEnable;
                    break;

                case CommandLst.DelCommand:
                    _Enable_DelCommand = IsEnable;
                    break;

                case CommandLst.PrintCommand:
                    _Enable_PrintCommand = IsEnable;
                    break;

                case CommandLst.PreviewCommand:
                    _Enable_PreviewCommand = IsEnable;
                    break;

                case CommandLst.ExportCommand:
                    _Enable_ExportCommand = IsEnable;
                    break;

                case CommandLst.ApproveCommand:
                    _Enable_ApproveCommand = IsEnable;
                    break;

                case CommandLst.SMSCommand:
                    _Enable_SMSCommand = IsEnable;
                    break;

                case CommandLst.Ext1Command:
                    _Enable_Ext1Command = IsEnable;
                    break;

                case CommandLst.Ext2Command:
                    _Enable_Ext2Command = IsEnable;
                    break;

                case CommandLst.Ext3Command:
                    _Enable_Ext3Command = IsEnable;
                    break;

                case CommandLst.Ext4Command:
                    _Enable_Ext4Command = IsEnable;
                    break;

                case CommandLst.Ext5Command:
                    _Enable_Ext5Command = IsEnable;
                    break;

                case CommandLst.CloseCommand:
                    _Enable_CloseCommand = true;
                    break;
            }
            Messenger.Default.Send<BtnEnableMessage>(new BtnEnableMessage() { pbutton = "IsEnable" + pCommand.ToString() });
        }

        public void SetCloseCommandEnable(bool isEnable) {
            _Enable_CloseCommand = isEnable;
            Messenger.Default.Send<BtnEnableMessage>(new BtnEnableMessage() { pbutton = "IsEnableCloseCommand" });
        }

        public void Set_CommandVisibilty() {
            foreach (CommandLst command in Enum.GetValues(typeof(CommandLst))) {
                Set_CommandVisibilty(command);
            }
        }

        public void Set_CommandVisibilty(CommandLst pCommand) {
            Messenger.Default.Send<BtnVisibleMessage>(new BtnVisibleMessage() { pbutton = "Vis" + pCommand.ToString().Remove(pCommand.ToString().Length - 7, 7) });
            Messenger.Default.Send<BtnVisibleMessage>(new BtnVisibleMessage() { pbutton = "CoreLabel" + pCommand.ToString().Remove(pCommand.ToString().Length - 7, 7) });
            Messenger.Default.Send<BtnVisibleMessage>(new BtnVisibleMessage() { pbutton = "Core" + pCommand.ToString().Remove(pCommand.ToString().Length - 7, 7) + "Source" });
        }

        public void ReBinding_Command(CommandLst pCommand) {
            Messenger.Default.Send<BtnCommandMessage>(new BtnCommandMessage() { pbutton = "Core" + pCommand.ToString() });
        }

        private void Run_Command(CommandLst pCommand) {
            switch (pCommand) {
                case CommandLst.ResetCommand:
                    Run_ResetCommand();
                    break;

                case CommandLst.SearchCommand:
                    Run_SearchCommand();
                    break;

                case CommandLst.AddCommand:
                    Run_AddCommand();
                    break;

                case CommandLst.SaveCommand:
                    Run_SaveCommand();
                    IsSave = true;
                    break;

                case CommandLst.SavePrintCommand:
                    Run_SavePrintCommand();
                    break;

                case CommandLst.DelCommand:
                    Run_DelCommand();
                    break;

                case CommandLst.PrintCommand:
                    Run_PrintCommand();
                    break;

                case CommandLst.PreviewCommand:
                    Run_PreviewCommand();
                    break;

                case CommandLst.ExportCommand:
                    Run_ExportCommand();
                    break;

                case CommandLst.ApproveCommand:
                    Run_ApproveCommand();
                    break;

                case CommandLst.SMSCommand:
                    Run_SMSCommand();
                    break;

                case CommandLst.Ext1Command:
                    Run_Ext1Command();
                    break;

                case CommandLst.Ext2Command:
                    Run_Ext2Command();
                    break;

                case CommandLst.Ext3Command:
                    Run_Ext3Command();
                    break;

                case CommandLst.Ext4Command:
                    Run_Ext4Command();
                    break;

                case CommandLst.Ext5Command:
                    Run_Ext5Command();
                    break;

                case CommandLst.CloseCommand:
                    Run_CloseCommand();
                    break;

                case CommandLst.ListViewExportCommand:
                    Run_ListViewExportCommand(null);
                    break;

                case CommandLst.ListViewExportAllCommand:
                    Run_ListViewExportAllCommand(null);
                    break;
            }
        }

        public void Run_Base_Command(CommandLst pCommand) {
            switch (pCommand) {
                case CommandLst.ResetCommand:
                    Base_ResetCommand(null);
                    break;

                case CommandLst.SearchCommand:
                    Base_SearchCommand(null);
                    break;

                case CommandLst.AddCommand:
                    Base_AddCommand(null);
                    break;

                case CommandLst.SaveCommand:
                    Base_SaveCommand(null);
                    break;

                case CommandLst.SavePrintCommand:
                    Base_SavePrintCommand(null);
                    break;

                case CommandLst.DelCommand:
                    Base_DelCommand(null);
                    break;

                case CommandLst.PrintCommand:
                    Base_PrintCommand(null);
                    break;

                case CommandLst.PreviewCommand:
                    Base_PreviewCommand(null);
                    break;

                case CommandLst.ExportCommand:
                    Base_ExportCommand(null);
                    break;

                case CommandLst.ApproveCommand:
                    Base_ApproveCommand(null);
                    break;

                case CommandLst.SMSCommand:
                    Base_SMSCommand(null);
                    break;

                case CommandLst.Ext1Command:
                    Base_Ext1Command(null);
                    break;

                case CommandLst.Ext2Command:
                    Base_Ext2Command(null);
                    break;

                case CommandLst.Ext3Command:
                    Base_Ext3Command(null);
                    break;

                case CommandLst.Ext4Command:
                    Base_Ext4Command(null);
                    break;

                case CommandLst.Ext5Command:
                    Base_Ext5Command(null);
                    break;
            }
        }

        #region Template Command

        private RelayCommand<object> __Base_PopPageCommand;
        public RelayCommand<object> Base_PopPageCommand {
            get {
                if (__Base_PopPageCommand == null) {
                    __Base_PopPageCommand = new RelayCommand<object>((param) => Base_Pop_Page(param));
                }
                return __Base_PopPageCommand;
            }
        }


        private RelayCommand<object> _ListViewExportCommand;
        public RelayCommand<object> ListViewExportCommand {
           get {
               if (_ListViewExportCommand == null) {
                   //_ListViewExportCommand = new RelayCommand<object>((param) => Run_ListViewExportCommand(param));
                   _ListViewExportCommand = new RelayCommand<object>((param) => Base_ListViewExportCommand(param));
               }
               return _ListViewExportCommand;
           }
        }

        private RelayCommand<object> _ListViewExportAllCommand;
        public RelayCommand<object> ListViewExportAllCommand {
            get {
                if (_ListViewExportAllCommand == null) {
                    //_ListViewExportAllCommand = new RelayCommand<object>((param) => Run_ListViewExportAllCommand(param));
                    _ListViewExportAllCommand = new RelayCommand<object>((param) => Base_ListViewExportAllCommand(param));
                }
                return _ListViewExportAllCommand;
            }
        }

        private RelayCommand<object> _GridControlExportCommand;
        public RelayCommand<object> GridControlExportCommand {
            get {
                if (_GridControlExportCommand == null) {
                    _GridControlExportCommand = new RelayCommand<object>((param) => Run_GridControlExportCommand(param));
                }
                return _GridControlExportCommand;
            }
        }
        #endregion
    }
}
