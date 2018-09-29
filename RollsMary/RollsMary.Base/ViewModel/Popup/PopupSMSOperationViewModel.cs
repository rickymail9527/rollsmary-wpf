using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;

namespace RollsMary.Base.ViewModel.Popup {

    public class PopupSMSOperationViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupSMSOperationViewModel>(TypeKey);
        }

        #region private properties
        #endregion private properties

        #region requests
        #endregion requests

        //Constructor
        public PopupSMSOperationViewModel() {
        }


        #region commands
        #endregion commands

        #region getters and setters
        private SMSResultModel __SMSResultData = null;
        public SMSResultModel SMSResultData {
            get { return __SMSResultData; }
            set { Set(() => SMSResultData, ref __SMSResultData, value); }
        }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SMSOPERATION;
            TitleName = "";
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null && ParamIn as ModelBase != null && ParamIn.bData as SMSResultModel != null) {
                SMSResultData = ParamIn.bData as SMSResultModel;
            }
        }
        #endregion public functions

        #region private functions
        #endregion private functions

    }
}