
using GalaSoft.MvvmLight.Command;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Rolling.ViewModel.Popup {
    public class PopupRollingCentreExchangeCurrViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        private IRollingRepository __repository;

        public PopupRollingCentreExchangeCurrViewModel(IRollingRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPROLLINGEXCHANGE;

            ModuleTitle = Lang.txtRollingCentreExchangeCurr;
            TitleName = Lang.txtRollingCentreExchangeCurr;

            base.Set_ViewModel();
        }

        public override void Preload() {

            SetRollingCentreRtnCurrRp _u = __repository.SetRollingCentreRtnCurr((SetRollingCentreRtnCurrRt)ParamIn.bRt);

            if (_u.ErrCode == 0) {
                CanDel = false;
                CanExchange = true;
                RollingCentreRtnCurrData = new ObservableCollection<SetRollingCentreRtnCurrResult>(_u.wLst);

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
            }

            base.Preload();
        }

        #region Command
        //protected RelayCommand __DelCommand;
        //public RelayCommand DelCommand {
        //    get {
        //        return __DelCommand ??
        //               (__DelCommand =
        //                   new RelayCommand(Check_Del_Exchange)
        //               );
        //    }
        //}


        protected RelayCommand __SubmitCommand;
        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(Check_Exchange)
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

        #region Data Binding



        private bool __CanExchange = true;
        public bool CanExchange { get { return __CanExchange; } set { Set(() => CanExchange, ref __CanExchange, value); } }

        private bool __CanDel = false;
        public bool CanDel { get { return __CanDel; } set { Set(() => CanDel, ref __CanDel, value); } }


        private ObservableCollection<SetRollingCentreRtnCurrResult> __RollingCentreRtnCurrData = new ObservableCollection<SetRollingCentreRtnCurrResult>();
        public ObservableCollection<SetRollingCentreRtnCurrResult> RollingCentreRtnCurrData { get { return __RollingCentreRtnCurrData; } set { Set(() => RollingCentreRtnCurrData, ref __RollingCentreRtnCurrData, value); } }


        //private string __wRollBackRemark = "";
        //public string wRollBackRemark { get { return __wRollBackRemark; } set { Set(() => wRollBackRemark, ref __wRollBackRemark, value); } }

        #endregion

        #region Function
        //private void Check_Del_Exchange() {
        //    Check_ActionCodeProcess("DELETE", ParamIn, ViewModelCode.POPROLLINGEXCHANGE);
        //}

        private void Check_Exchange() {
            Check_ActionCodeProcess("UPDATE", ParamIn, ViewModelCode.POPROLLINGEXCHANGE);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            switch (pActionType) {
                case "UPDATE":

                    ((SetRollingCentreRtnCurrRt)pParam.bRt).pUpdBy = UpdateUserRid ?? 0;
                    ((SetRollingCentreRtnCurrRt)pParam.bRt).pAuthBy = UpdateAuthRid ?? 0;
                    ((SetRollingCentreRtnCurrRt)pParam.bRt).pTryRun = 'N';

                    SetRollingCentreRtnCurrRp _u = __repository.SetRollingCentreRtnCurr((SetRollingCentreRtnCurrRt)pParam.bRt);
                    if (_u.ErrCode == 0) {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                        Run_CloseCommand(PopupResultType.Success);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                    }

                    break;
                    //case "DELETE":

                    //    Base.BaseService.SetTransferCentreRollBackRp _rp = Set_TransferCentreRollBack(new Base.BaseService.SetTransferCentreRollBackRt() {
                    //        bMainCompNo = LoginInfo.wCompMainNo,
                    //        bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                    //        bMainCounter = LoginInfo.wCounterMain,
                    //        pType = "ROLLING_EXCHANGE",
                    //        pRemark = wRollBackRemark,
                    //        pRollBackGUID = ParamIn.bGuid,
                    //        pTryRun = 'N',
                    //        pIsTransfer = 'Y',
                    //        pUpdBy = UpdateUserRid ?? 0,
                    //        pAuthBy = UpdateAuthRid ?? 0,
                    //    });

                    //    if (_rp.ErrCode == 0) {
                    //        ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                    //        PopupClose(true);
                    //    } else {
                    //        ShowMessage(DialogType.Error, _rp.msg);
                    //    }

                    //    break;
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
