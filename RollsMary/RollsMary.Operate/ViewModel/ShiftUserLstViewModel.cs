using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel {
    /// <summary>
    /// 營運管理Dtl->跟單員工->搜索
    /// </summary>
    public class ShiftUserLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShiftUserLstViewModel>(TypeKey);
        }

        private OperateDbRepository __repository = new OperateDbRepository();
        //R#26556 Update 2017-2-4 抽人的時候不再用wDeptCode，轉用wType，營運不再用wDutyCompNo，用wOperateLocationGrp	
        private long? __operateLocationGrp;
        private string __wType;
        private int __wCompNo;

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.OPERATE_FOLLOWSTAFF;
            ModuleTitle = "";

            base.Set_ViewModel();
        }
        public override void Preload() {
            base.Preload();


            if (ParamIn.bData != null && ParamIn.bData is GetOperateTranStaffResult) {
                __operateLocationGrp = (ParamIn.bData as GetOperateTranStaffResult).wLocationGrpRid;
                __wType = (ParamIn.bData as GetOperateTranStaffResult).wType;
                __wCompNo = (ParamIn.bData as GetOperateTranStaffResult).wCompNo;
            }
            if (ParamIn.bActionType == ActionType.INSERT)
                IsEnableSelect = true;
            else
                IsEnableSelect = false;
            LoadData();
        }

        private ObservableCollection<OP_GetAllShiftUserResult> __OP_GetAllShiftUserLst;
        public ObservableCollection<OP_GetAllShiftUserResult> OP_GetAllShiftUserLst { get { return __OP_GetAllShiftUserLst; } set { Set(() => OP_GetAllShiftUserLst, ref __OP_GetAllShiftUserLst, value); } }

        private char __capitalType;
        public char capitalType {
            get { return __capitalType; }
            set {
                Set(() => capitalType, ref __capitalType, value);
            }
        }

        private bool __isEnableSelect = false;
        public bool IsEnableSelect {
            get { return __isEnableSelect; }
            set {
                Set(() => IsEnableSelect, ref __isEnableSelect, value);
            }
        }

        //Command Function
        //Just override the command which you use.

        //Grid Command
        private ICommand __selectGrid;
        public ICommand selectGrid {
            get {
                if (__selectGrid == null) {
                    __selectGrid = new RelayCommand<OP_GetAllShiftUserResult>((param) => SelectData(param));
                }
                return __selectGrid;
            }
        }

        public override void Run_SearchCommand() {
            LoadData();
        }

        #region Function
        private async void LoadData() {
            try {
                IsBusy = true;
                OP_GetAllShiftUserRt _rt = new OP_GetAllShiftUserRt();
                _rt.pOperateLocationGrpField = __operateLocationGrp ?? 0;
                _rt.pTypeField = __wType; //"OPERATE";OP#2323 營運跟單員工區分 場面和營運 20170322 
                //_rt.pDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8).Date;
                _rt.pDateField = DateTime.UtcNow.AddHours(8).Date;
                _rt.pShiftField = LoginInfo.wInputShift.First();
                _rt.pSetDatetimeField = DateTime.UtcNow.AddHours(8);
                _rt.pCompNoField = __wCompNo;
                OP_GetAllShiftUserRp _u = await __repository.OP_GetAllShiftUser(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        OP_GetAllShiftUserLst = new ObservableCollection<OP_GetAllShiftUserResult>(_u.wLst);
                    } else {
                        if (OP_GetAllShiftUserLst != null)
                            OP_GetAllShiftUserLst.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void SelectData(OP_GetAllShiftUserResult pRecord) {
            if (OP_GetAllShiftUserLst.Where(s => s.wStatusField != 'O').Count() > 0) {
                ShowMessage(DialogType.Error, Lang.typeOPERATE_FOLLOWSTAFF_Core + Lang.txtError);
            } else if (!IsEnableSelect) {
                ShowMessage(DialogType.Information, Lang.global_txtHasPeddingFollowStaff);
            } else {
                ParamOut = new Model.ShiftUserModel() { ShiftUserData = pRecord };
                PopupClose(true);
            }
        }
        #endregion

    }
}