using GalaSoft.MvvmLight.Command;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {

    public class UcCRMBarSubHeaderViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarSubHeaderViewModel>(TypeKey);
        }

        #region private properties
        private string __wAuthCName = "";
        private string __wAgentCodeIn = "";
        private string __wAuthAgentCodeIn = null;

        private string __AgentType = "";

        private Service.BaseRepository __repository = new Service.BaseRepository();
        #endregion private properties
        #region commands
        public RelayCommand<object> ShowDtl_Command { get; private set; }
        public UcCRMBarSubHeaderViewModel() {
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));
        }


        #endregion commands

        #region getters and setters

        private UcCRMBarAgentProfileViewModel __UcCRMBarAgentProfileVM;
        //public UcCRMBarAgentProfileViewModel UcCRMBarAgentProfileVM {
        //    get {
        //        if (__UcCRMBarAgentProfileVM == null) {
        //            __UcCRMBarAgentProfileVM = new UcCRMBarAgentProfileViewModel();
        //        }
        //        return __UcCRMBarAgentProfileVM;
        //    }
        //}

        //private Visibility __isCRMTopBar_Visibility = Visibility.Collapsed;
        //public Visibility ShowCRMTopBar {
        //    get { return __isCRMTopBar_Visibility; }
        //    set { Set(() => ShowCRMTopBar, ref __isCRMTopBar_Visibility, value); }
        //}

        private string __wImage = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-down-arrow-blue.png";
        public string wImage {
            get { return __wImage; }
            set {
                Set(() => wImage, ref __wImage, value);
            }
        }

        private string __wSubTitle = "";
        public string wSubTitle {
            get { return __wSubTitle; }
            set {
                Set(() => wSubTitle, ref __wSubTitle, value);
            }
        }

        private string __wSubTitle2 = "";
        public string wSubTitle2 {
            get { return __wSubTitle2; }
            set {
                Set(() => wSubTitle2, ref __wSubTitle2, value);
            }
        }

        private string __wSubTitle3 = "";
        public string wSubTitle3 {
            get { return __wSubTitle3; }
            set {
                Set(() => wSubTitle3, ref __wSubTitle3, value);
            }
        }

        private bool __IsShowSub;
        public bool IsShowSub {
            get { return __IsShowSub; }
            set {
                Set(() => IsShowSub, ref __IsShowSub, value);
            }
        }
        #endregion

        #region public functions

        #endregion public functions

        #region private functions
        private void Check_Detail(string DetailTitle) {
            IsShowSub = !IsShowSub;
            wImage = IsShowSub ? "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-up-arrow-blue.png" :
                "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-down-arrow-blue.png";
        }

        #endregion private functions


    }




}