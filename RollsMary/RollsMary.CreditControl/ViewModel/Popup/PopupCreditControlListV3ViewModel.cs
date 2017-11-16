using RollsMary.Base.ViewModel;
using RollsMary.CreditControl.Service;
using RollsMary.CreditControl.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.CreditControl.ViewModel.Popup {

    public class PopupCreditControlListV3ViewModel : ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcCreditTabItemVM != null) {
                __UcCreditTabItemVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupCreditControlListV3ViewModel>(TypeKey);
        }

        #region private properties
        private CreditControlRepository __repository = new CreditControlRepository();
        private Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();
        #endregion

        #region Constructor
        public PopupCreditControlListV3ViewModel() {
        }
        #endregion

        #region Command

        #endregion

        #region getters and setters
        private CreditTabItemViewModel __UcCreditTabItemVM;
        public CreditTabItemViewModel UcCreditTabItemVM {
            get {
                if (__UcCreditTabItemVM == null) {
                    __UcCreditTabItemVM = new CreditTabItemViewModel();
                }
                return __UcCreditTabItemVM;
            }
        }

        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPLIST;
            ModuleTitle = "";
            TitleName = Lang.txtDetailInfo;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                Set_CommandEnable(CommandLst.ExportCommand, false);
                UcCreditTabItemVM.Load_AgentContactDetail(ParamIn.bAgentCodeIn, CreditTabItemVisType.All);
            }
            base.Preload();
        }


        #endregion

        #region private function
        private string Convert_10K(decimal? pvalue) {
            return ((decimal)__converter_10K.Convert(pvalue ?? 0, null, null, null)).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }
        #endregion
    }
}