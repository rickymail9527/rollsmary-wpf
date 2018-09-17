using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.Model;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace RollsMary.Operate.ViewModel.Popup {
    public class PopupLocationMovementViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupLocationMovementViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupLocationMovementViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPLOCATIONMOVEMENT;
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

        private string _LocationNew = "";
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
            object[] pItems = (object[])ParamIn.bData;
            GetFollowStaffLstResult fs = (GetFollowStaffLstResult)pItems[0];
            MenuItemLocation ml = (MenuItemLocation)pItems[1];

            var lst = new List<OpStaffLocationMovement>() { new OpStaffLocationMovement {
                RowID = 0,
                RecordState = 'I',
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wDutyLocation = ml.ParentCode,
                wDutyLocation_Org = fs.wDutyLocation,
                wDutySiteCode = ml.Code,
                wDutySiteCode_Org = fs.wDutySiteCode,
                wOpFollowStaffRID = fs.RowID,
                wRejectReason= "",
                wStatus = "I",
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = DateTime.UtcNow.AddHours(8)
            } };
            var _rt = new SetOpStaffLocationMovementRt() {
                pOpStaffLocationMovementLst = lst.ToArray(),
                pReturnResultSet = 'N'
            };
            var rp = __repositoryDb.SetOpStaffLocationMovement(_rt);
            if (rp.msg == "OK") {
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, rp.msg);
            }
            
        }

        #endregion
    }
}
