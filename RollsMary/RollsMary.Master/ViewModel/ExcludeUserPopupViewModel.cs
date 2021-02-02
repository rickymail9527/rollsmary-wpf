using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Model;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class ExcludeUserPopupViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            UcStaffVM.Cleanup();

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ExcludeUserPopupViewModel>(TypeKey);
        }

        /// <summary>
        /// Initializes a new instance of the PopupRollingConfirmViewMode class.
        /// </summary>
        public ExcludeUserPopupViewModel() {
            FunctionCd = ViewModelCode.EXCLUDEUSERPOPUP;
            TitleName = Lang.txtExcludeUser_Add;
        }



        public override void Preload() {

            //if (ParamIn is GetExcludeUserResult) {
            //    GetExcludeUserResult = (GetExcludeUserResult)ParamIn;
            //}

            GetExcludeUserResult = new GetExcludeUserResult();
            GetExcludeUserResult.RecordState = "I";

            base.Preload();
        }
        private string _actionType;


        private UcUserViewModel _UcStaffVM;
        public UcUserViewModel UcStaffVM {
            get {
                if (_UcStaffVM == null) {
                    _UcStaffVM = new UcUserViewModel();
                    // _UcStaffVM.PropertyChanged += _UcStaffVM_PropertyChanged;
                    //_UcStaffVM.wDeptFilter = "HOUSEKEEPER";
                    _UcStaffVM.VisNameLabel = Visibility.Collapsed;
                    //_UcStaffVM.UsrDataLst = _UcStaffVM.UsrDataLst.Where(a => a.wDept == "HOUSEKEEPER").ToList();
                    //_UcStaffVM.UsrDataFullLst = _UcStaffVM.UsrDataFullLst.Where(a => a.wDept == "HOUSEKEEPER").ToList();
                }
                return _UcStaffVM;
            }
            set {
                Set(() => UcStaffVM, ref _UcStaffVM, value);
            }
        }

        private GetExcludeUserResult _GetExcludeUserResult;
        public GetExcludeUserResult GetExcludeUserResult {
            get {
                return _GetExcludeUserResult;
            }
            set {
                Set(() => GetExcludeUserResult, ref _GetExcludeUserResult, value);
            }
        }


        private string _usrId = "";
        public string UsrId {
            get {
                return _usrId;
            }
            set {
                Set(() => UsrId, ref _usrId, value);
            }
        }

        private string _wCName = "";
        public string wCName {
            get {
                return _wCName;
            }
            set {
                Set(() => wCName, ref _wCName, value);
            }
        }

        private string _wDeptDesc = "";
        public string wDeptDesc {
            get {
                return _wDeptDesc;
            }
            set {
                Set(() => wDeptDesc, ref _wDeptDesc, value);
            }
        }



        #region ICommand

        private ICommand _CancelCommand;
        public ICommand CancelCommand {
            get {
                if (_CancelCommand == null) {

                    _CancelCommand = new RelayCommand<object>((param) => Cancel());
                }
                return _CancelCommand;
            }
        }

        public void Cancel() {

            base.Run_CloseCommand(PopupResultType.Success);
        }


        private ICommand _SubmitCommand;
        public ICommand SubmitCommand {
            get {
                if (_SubmitCommand == null) {

                    _SubmitCommand = new RelayCommand<object>((param) => Submit());
                }
                return _SubmitCommand;
            }
        }
        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            //if (pFunctionCd == ViewModelCode.EXCLUDEUSERPOPUP && pRtnType == PopupResultType.Success) {
            //    GetExcludeUserResult.OrgBankAccNum = GetExcludeUserResult.BankAccNum;
            //    ParamOut = new ModelBase() { bData = GetExcludeUserResult, bFunctionCd = ViewModelCode.EXCLUDEUSERPOPUPCONFIRM, bActionType = ParamIn.bActionType };
            //    base.Run_CloseCommand(PopupResultType.Success);

            //}
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }


        public void Submit() {
            ///*
            //            GetExcludeUserResult.OrgBankAccNum = GetExcludeUserResult.BankAccNum;
            //            ParamOut = new ModelBase() { bData = GetExcludeUserResult, bFunctionCd = ViewModelCode.POPUPADDNEWBANKACCOUNT, bActionType = ParamIn.bActionType };

            //*/
            //CreatePopup(typeof(PopupAddNewBankConfirmView), ViewModelCode.EXCLUDEUSERPOPUPCONFIRM, GetExcludeUserResult, false, ActionType.INSERT, true);

            if (!ShowDialogMessage("新增轄免名單用戶\n\n用戶登入名稱:" + UcStaffVM.UsrData.wUsrId + "\n用戶名稱:" + UcStaffVM.UsrData.wUsrCName + " \n部門: " + GetExcludeUserResult.wDeptDesc, DialogType.Confirm)) {
                return;
            }

            //if (!ShowDialogMessage("新增轄免名單用戶\n\n用戶登入名稱:" + GetExcludeUserResult.UsrId + "\n用戶名稱:" + GetExcludeUserResult.wCName + " \n部門: " + GetExcludeUserResult.wDeptDesc, DialogType.Confirm)) {
            //    return;
            //}

            base.Run_CloseCommand(PopupResultType.Success);
        }
        #endregion RelayCommand
    }
}

