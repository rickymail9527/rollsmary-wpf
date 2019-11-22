using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Poker.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Poker.ViewModel.Popup {
    public class PopupPokerCentreConfirmViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupPokerCentreConfirmViewModel>(TypeKey);
        }

        protected RelayCommand __SubmitCommand;
        protected RelayCommand __CancelCommand;

        public PopupPokerCentreConfirmViewModel() {
            FunctionCd = ViewModelCode.POKERCENTRCONFIRM;
            //Set title here
            TitleName = SysInfo.PopupDtlTitle;
        }

        public override void Preload() {
            PokerCentreConfirmModel = (PokerCentreConfirmModel)ParamIn;
            if (PokerCentreConfirmModel.wFundActionType == "FUNDIN") {
                PokerCentreConfirmModel.wFundActionType_Display = Lang.txtPokerActualAmt;
            } else {
                PokerCentreConfirmModel.wFundActionType_Display = Lang.txtPokerRecType_FundOut;
            }
            base.Preload();
        }

        private PokerCentreConfirmModel _pokerCentreConfirmModel;
        public PokerCentreConfirmModel PokerCentreConfirmModel {
            get { return _pokerCentreConfirmModel; }
            set { Set(() => PokerCentreConfirmModel, ref _pokerCentreConfirmModel, value); }
        }

        #region RelayCommand

        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(() => PopupClose(true))
                       );
            }
        }

        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }


        #endregion RelayCommand
    }
}
