using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.Model;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Operate.ViewModel.Popup {
    public class PopupChangeLocationViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupChangeLocationViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupChangeLocationViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPOPERATETRANFOLLOWDTL;
            ModuleTitle = "";
            TitleName = "";

            base.Set_ViewModel();
        }

        public override void Preload() {
            object[] pItems = (object[])ParamIn.bData;
            GetFollowStaffLstResult fs = (GetFollowStaffLstResult)pItems[0];
            MenuItemLocation ml = (MenuItemLocation)pItems[1];
            long rowid = ParamIn.bRowID;
            LocationOld = fs.wDutyLocationName + " | " + fs.wDutySiteName;
            CName = fs.wFollowByCName;
            LocationNew = ml.ParentTitle + " | " + ml.Title;
            base.Preload();
        }
        #endregion

        #region properties
        private string _CName = "";
        public string CName {
            get { return _CName; }
            set {
                Set(() => CName, ref _CName, value);
            }
        }

        private string _LocationOld = "";
        public string LocationOld {
            get { return _LocationOld; }
            set {
                Set(() => LocationOld, ref _LocationOld, value);
            }
        }

        private string _LocationNew = "澳門|新葡京";
        public string LocationNew {
            get { return _LocationNew; }
            set {
                Set(() => LocationNew, ref _LocationNew, value);
            }
        }

        #endregion

        #region Command
        protected RelayCommand<object> _ConfirmCommand;
        public RelayCommand<object> ConfirmCommand {
            get {
                return _ConfirmCommand ??
                       (_ConfirmCommand =
                           new RelayCommand<object>((param) => OperateSettle(param))
                       );
            }
        }

        protected RelayCommand _CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return _CancelCommand ??
                       (_CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }
        #endregion

        #region function
        private void OperateSettle(object pSettleDate) {
            //CheckOperateStatusBeforeSettleRp _rp = await __repositoryDb.CheckOperateStatusBeforeSettle(new CheckOperateStatusBeforeSettleRt() { pOperateTranRID = ((EOperateSettleProcessRt)ParamIn.bRt).pOperateTranRID });
            Run_CloseCommand(PopupResultType.Success);
        }

        #endregion
    }
}
