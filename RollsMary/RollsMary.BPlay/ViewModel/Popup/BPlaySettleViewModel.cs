using GalaSoft.MvvmLight.Command;
using RollsMary.BPlay.BPlayService;
using RollsMary.BPlay.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Windows;

namespace RollsMary.BPlay.ViewModel.Popup {
    public class BPlaySettleViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        private IBPlayRepository __repository;

        public BPlaySettleViewModel(IBPlayRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.BPLAY_SETTLE;

            ModuleTitle = Lang.typeBPLAY_SETTLE_Core;
            TitleName = Lang.typeBPLAY_SETTLE_Core;

            base.Set_ViewModel();
        }

        private string __DeleteSettle = "N";
        public string DeleteSettle {
            get { return __DeleteSettle; }
            set {
                if (__DeleteSettle != value) {
                    Set(() => DeleteSettle, ref __DeleteSettle, value);
                }
            }
        }

        private string __IsByPassMthComm = "N";
        public string IsByPassMthComm {
            get { return __IsByPassMthComm; }
            set {
                if (__IsByPassMthComm != value) {
                    Set(() => IsByPassMthComm, ref __IsByPassMthComm, value);
                }
            }
        }


        private Visibility __IsDeleteVis = Visibility.Collapsed;
        public Visibility IsDeleteVis {
            get { return __IsDeleteVis; }
            set {
                if (__IsDeleteVis != value) {
                    Set(() => IsDeleteVis, ref __IsDeleteVis, value);
                }
            }
        }

        private Visibility __IsByPassMthCommVis = Visibility.Collapsed;
        public Visibility IsByPassMthCommVis {
            get { return __IsByPassMthCommVis; }
            set {
                if (__IsByPassMthCommVis != value) {
                    Set(() => IsByPassMthCommVis, ref __IsByPassMthCommVis, value);
                }
            }
        }

        public override void Preload() {
            if (((SetBPlaySettleRt)ParamIn.bRt).pIsAdminMode) {
                IsDeleteVis = Visibility.Visible;
            }

            if (((SetBPlaySettleRt)ParamIn.bRt).pIsSecretPlay) {
                IsByPassMthCommVis = Visibility.Visible;
            }

            base.Preload();
        }

        #region Command
        protected RelayCommand<object> __SubmitCommand;
        public RelayCommand<object> SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand<object>((param) => Check_Settle(param))
                       );
            }
        }

        protected RelayCommand __CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }

        #endregion

        #region Function

        private void Check_Settle(object pSettleDate) {
            if (pSettleDate != null) {
                ((SetBPlaySettleRt)ParamIn.bRt).pSettleDate = (DateTime)pSettleDate;
            }

            if (DeleteSettle == "Y") {
                ((SetBPlaySettleRt)ParamIn.bRt).pIsDelete = "Y";
            }

            if (IsByPassMthComm == "Y") {
                ((SetBPlaySettleRt)ParamIn.bRt).pIsByPassMthComm = 'Y';
            }


            Check_ActionCodeProcess("UPDATE", ParamIn, ViewModelCode.BPLAY_SETTLE);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            ((SetBPlaySettleRt)pParam.bRt).pUpdBy = UpdateUserRid ?? 0;

            switch (pFunctionCd) {
                case ViewModelCode.BPLAY_SETTLE:

                    SetBPlaySettleRp _u = __repository.SetBPlaySettle((SetBPlaySettleRt)pParam.bRt);
                    if (_u.ErrCode == 0) {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        Run_CloseCommand(PopupResultType.Success);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + " " + _u.msg);
                    }

                    break;
            }
        }


        #endregion

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();
        }


    }

}