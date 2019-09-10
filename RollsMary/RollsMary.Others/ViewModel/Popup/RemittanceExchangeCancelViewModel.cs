using GalaSoft.MvvmLight.Command;
using RollsMary.Others.Model;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SUNERP_EX;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using System.Windows;

namespace RollsMary.Others.ViewModel.Popup {
    public class RemittanceExchangeCancelViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RemittanceExchangeCancelViewModel>(TypeKey);
        }

        private IOthersRepository __repository;

        public RemittanceExchangeCancelViewModel(IOthersRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {

            FunctionCd = ViewModelCode.SUNERP_REMITTANCE_CANCEL;
            ModuleTitle = Lang.txtRemittanceCancel;
            TitleName = Lang.txtRemittanceCancel;

            base.Set_ViewModel();
        }

        public override void Preload() {

            base.Preload();
        }

        private string __CancelRemark;
        public string CancelRemark { get { return __CancelRemark; } set { Set(() => CancelRemark, ref __CancelRemark, value); } }



        protected RelayCommand _CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return _CancelCommand ??
                       (_CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }


        public override void Run_SaveCommand() {

            ((GetRemittanceTranExchangeHeaderModel)((EditRemittanceTranMessage)ParamIn).bData).SubList.FirstOrDefault().CancelRemark = CancelRemark;

            SetRemittanceExchangeRp _u = __repository.SetRemittanceExchange(
            new SetRemittanceExchangeRt() {
                bMainCompNo = LoginInfo.wCompMainNo,
                pCompNo = LoginInfo.wCompNo,
                bCageCodeIn = LoginInfo.wCageCodeIn,
                bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                bMainCounter = LoginInfo.wCounterMain,
                pData = ((GetRemittanceTranExchangeHeaderModel)((EditRemittanceTranMessage)ParamIn).bData).SubList.ToArray(),
                pUpdBy = UpdateUserRid ?? 0,
                pAuthBy = UpdateAuthRid ?? 0,
                pTryRun = 'N',
                pIsCancel = 'Y',
                pIsReserved = 'N',

            });

            if (_u.ErrCode == 0) {
                PopupClose(true);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
            }

        }




    }

}