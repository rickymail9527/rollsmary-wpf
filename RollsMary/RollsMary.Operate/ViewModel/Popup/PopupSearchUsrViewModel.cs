using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;

namespace RollsMary.Operate.ViewModel.Popup {
    public class PopupSearchUsrViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupFollowStaffViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupSearchUsrViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPSEARCHUSR;
            ModuleTitle = "";
            TitleName = "";

            base.Set_ViewModel();
        }

        public override void Preload() {
            //TranNo = ParamIn.bRefNo;
            LoadFollowUser();
            base.Preload();
        }
        #endregion

        #region properties

        private ObservableCollection<FollowUser> _FollowUserList;
        public ObservableCollection<FollowUser> FollowUserList {
            get {
                return _FollowUserList;
            }
            set {
                Set(() => FollowUserList, ref _FollowUserList, value);
            }
        }

        private FollowUser _SelectedUsr;
        public FollowUser SelectedUsr {
            get {
                return _SelectedUsr;
            }
            set {
                Set(() => SelectedUsr, ref _SelectedUsr, value);
            }
        }

        #endregion
        #region Command

        protected RelayCommand<object> _CancelCommand;
        public RelayCommand<object> CancelCommand {
            get {
                return _CancelCommand ??
                       (_CancelCommand =
                           new RelayCommand<object>((param) => OnCancelCommand(param))
                       );
            }
        }

        protected RelayCommand<object> _ConfirmCommand;
        public RelayCommand<object> ConfirmCommand {
            get {
                return _ConfirmCommand ??
                       (_ConfirmCommand =
                           new RelayCommand<object>((param) => OnConfirmCommand(param))
                       );
            }
        }

        protected RelayCommand<object> _SerachDataCommand;
        public RelayCommand<object> SerachDataCommand {
            get {
                return _SerachDataCommand ??
                       (_SerachDataCommand =
                           new RelayCommand<object>((param) => OnSerachDataCommand(param))
                       );
            }
        }
        #endregion

        private void OnSerachDataCommand(object param) {
            if (param == null) {

            }
        }
        private void OnCancelCommand(object param) {
            Run_CloseCommand(PopupResultType.Cancel);
        }
        private void OnConfirmCommand(object param) {
            ParamOut = new ModelBase() { bData = this };
            Run_CloseCommand(PopupResultType.Success);
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "":
                    //OperateSettleSave(pParam.bRt as EOperateSettleProcessRt);
                    break;
            }
        }

        public void LoadFollowUser() {
            //測試數據
            FollowUserList = new ObservableCollection<FollowUser>() {
                new FollowUser(){ wUserCode="1", wCName="陳一文", wPosition="跟單員", wLastOnDutyTime = DateTime.Now, wShift = 1 },
                new FollowUser(){ wUserCode="2", wCName="陳二文", wPosition="跟單員", wLastOnDutyTime = DateTime.Now, wShift = 2 },
                new FollowUser(){ wUserCode="3", wCName="陳三文", wPosition="跟單員", wLastOnDutyTime = DateTime.Now, wShift = 1 },
                new FollowUser(){ wUserCode="4", wCName="陳四文", wPosition="跟單員", wLastOnDutyTime = DateTime.Now, wShift = 3 },
                new FollowUser(){ wUserCode="5", wCName="陳五文", wPosition="跟單員", wLastOnDutyTime = DateTime.Now, wShift = 1 },
            };
        }
    }
}
