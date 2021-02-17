using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentInfoViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentInfoViewModel>(TypeKey);
        }

        #region private properties
        //private string __wAuthCName = "";
        //private string __wAgentCodeIn = "";
        //private string __wAuthAgentCodeIn = null;
        private int __curAgentPhotoIndex = 0;

        private Service.BaseRepository __repository = new Service.BaseRepository();

        public UcCRMBarAgentInfoViewModel() {
            NextAgentPhotoCommand = new RelayCommand(OnNextAgentPhotoCommand);
            PreAgentPhotoCommand = new RelayCommand(OnPreAgentPhotoCommand);
        }
        #endregion private properties

        #region commands


        #endregion commands

        #region getters and setters
        private SUNCRM_GetAgentProfileResult __AgentInfo;
        public SUNCRM_GetAgentProfileResult AgentInfo {
            get { return __AgentInfo; }
            set {
                Set(() => AgentInfo, ref __AgentInfo, value);
            }
        }

        public RelayCommand NextAgentPhotoCommand { get; private set; }
        public RelayCommand PreAgentPhotoCommand { get; private set; }



        private string __wNumOfPhoto;

        public string wNumOfPhoto {
            get {
                __wNumOfPhoto = (__curAgentPhotoIndex + 1) + " / 5";
                return __wNumOfPhoto;
            }
        }

        private bool __IsAgentDocChangePhoto = false;
        public bool IsAgentDocChangePhoto {
            get { return __IsAgentDocChangePhoto; }
            set { Set(() => IsAgentDocChangePhoto, ref __IsAgentDocChangePhoto, value); }
        }

        private bool __IsShowAgentDocDtl = false;
        public bool IsShowAgentDocDtl { get { return __IsShowAgentDocDtl; } set { Set(() => IsShowAgentDocDtl, ref __IsShowAgentDocDtl, value); } }

        private bool __IsAgentDocChangeID = false;
        public bool IsAgentDocChangeID {
            get { return __IsAgentDocChangeID; }
            set { Set(() => IsAgentDocChangeID, ref __IsAgentDocChangeID, value); }
        }

        private bool __IsAgentDocChangePassport = false;

        public bool IsAgentDocChangePassport {
            get { return __IsAgentDocChangePassport; }
            set { Set(() => IsAgentDocChangePassport, ref __IsAgentDocChangePassport, value); }
        }

        private bool __IsAgentDocChangeApplicaion = false;

        public bool IsAgentDocChangeApplicaion {
            get { return __IsAgentDocChangeApplicaion; }
            set { Set(() => IsAgentDocChangeApplicaion, ref __IsAgentDocChangeApplicaion, value); }
        }

        private bool __IsAgentDocChangeSignature = false;

        public bool IsAgentDocChangeSignature {
            get { return __IsAgentDocChangeSignature; }
            set { Set(() => IsAgentDocChangeSignature, ref __IsAgentDocChangeSignature, value); }
        }

        private string __wNationality;

        public string wNationality {
            get { return __wNationality; }
            set { Set(() => wNationality, ref __wNationality, value); }
        }

        private string __wLang1;

        public string wLang1 {
            get { return __wLang1; }
            set { Set(() => wLang1, ref __wLang1, value); }
        }


        private UcPhotoViewModel __ucAgentPhotoVM;

        public UcPhotoViewModel UcAgentPhotoVM {
            get {
                if (__ucAgentPhotoVM == null) {
                    __ucAgentPhotoVM = new UcPhotoViewModel(Lang.txtUploadPhoto, FileCategory.AGENT.ToString(), "mAgent", null, FileType.PHOTO.ToString(), false);
                    __ucAgentPhotoVM.borderThickness = 0;
                    __ucAgentPhotoVM.IsShowDefaultPhoto = true;
                    __ucAgentPhotoVM.ucPhotoHeight = "100";
                    __ucAgentPhotoVM.ucPhotoWidth = "180";
                    __ucAgentPhotoVM.PropertyChanged += _UcAgentPhotoVM_PropertyChanged;
                }
                return __ucAgentPhotoVM;
            }
        }

        private void _UcAgentPhotoVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wPhoto" && UcAgentPhotoVM.wPhoto != null) {
                if (!IsAgentDocChangePhoto) {
                    IsShowAgentDocDtl = false;
                }
                IsAgentDocChangePhoto = false;
            }
        }

        private UcPhotoViewModel __ucAgentIDVM;

        public UcPhotoViewModel UcAgentIDVM {
            get {
                if (__ucAgentIDVM == null) {
                    __ucAgentIDVM = new UcPhotoViewModel(Lang.txtUploadID, FileCategory.AGENT.ToString(), "mAgent", null, FileType.ID.ToString(), false);
                    __ucAgentIDVM.borderThickness = 0;
                    __ucAgentIDVM.IsShowDefaultPhoto = true;
                    __ucAgentIDVM.PropertyChanged += _UcAgentIDVM_PropertyChanged;
                }
                return __ucAgentIDVM;
            }
        }

        private void _UcAgentIDVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wPhoto" && UcAgentIDVM.wPhoto != null) {
                if (!IsAgentDocChangeID) {
                    IsShowAgentDocDtl = false;
                }
                IsAgentDocChangeID = false;
            }
        }

        private UcPhotoViewModel __ucAgentPassportVM;

        public UcPhotoViewModel UcAgentPassportVM {
            get {
                if (__ucAgentPassportVM == null) {
                    __ucAgentPassportVM = new UcPhotoViewModel(Lang.txtUploadPassport, FileCategory.AGENT.ToString(), "mAgent", null, FileType.PASSPORT.ToString(), false);
                    __ucAgentPassportVM.borderThickness = 0;
                    __ucAgentPassportVM.IsShowDefaultPhoto = true;
                    __ucAgentPassportVM.PropertyChanged += _UcAgentPassportVM_PropertyChanged;
                }
                return __ucAgentPassportVM;
            }
        }

        private void _UcAgentPassportVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wPhoto" && UcAgentPassportVM.wPhoto != null) {
                if (!IsAgentDocChangePassport) {
                    IsShowAgentDocDtl = false;
                }
                IsAgentDocChangePassport = false;
            }
        }

        private UcPhotoViewModel __ucAgentApplicationVM;

        public UcPhotoViewModel UcAgentApplicationVM {
            get {
                if (__ucAgentApplicationVM == null) {
                    __ucAgentApplicationVM = new UcPhotoViewModel(Lang.txtUploadAppForm, FileCategory.AGENT.ToString(), "mAgent", null, FileType.APPLICATION.ToString(), false);
                    __ucAgentApplicationVM.borderThickness = 0;
                    __ucAgentApplicationVM.IsShowDefaultPhoto = true;
                    __ucAgentApplicationVM.PropertyChanged += _UcAgentApplicationVM_PropertyChanged;
                }
                return __ucAgentApplicationVM;
            }
        }

        private void _UcAgentApplicationVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wPhoto" && UcAgentApplicationVM.wPhoto != null) {
                if (!IsAgentDocChangeApplicaion) {
                    IsShowAgentDocDtl = false;
                }
                IsAgentDocChangeApplicaion = false;
            }
        }

        private UcPhotoViewModel __ucAgentSignatureVM;

        public UcPhotoViewModel UcAgentSignatureVM {
            get {
                if (__ucAgentSignatureVM == null) {
                    __ucAgentSignatureVM = new UcPhotoViewModel(Lang.txtUploadSignature, FileCategory.AGENT.ToString(), "mAgent", null, FileType.SIGNATURE.ToString(), false);
                    __ucAgentSignatureVM.borderThickness = 0;
                    __ucAgentSignatureVM.IsShowDefaultPhoto = true;
                    __ucAgentSignatureVM.PropertyChanged += _UcAgentSignatureVM_PropertyChanged;
                }
                return __ucAgentSignatureVM;
            }
        }

        private void _UcAgentSignatureVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wPhoto" && UcAgentSignatureVM.wPhoto != null) {
                if (!IsAgentDocChangeSignature) {
                    IsShowAgentDocDtl = false;
                }
                IsAgentDocChangeSignature = false;
            }
        }

        private UcPhotoViewModel __ucPhotoVM;

        public UcPhotoViewModel UcPhotoVM {
            get {
                return __ucPhotoVM;
            }
            set {
                Set(() => UcPhotoVM, ref __ucPhotoVM, value);
            }
        }

        //Application  Signature

        private List<UcPhotoViewModel> __ucPhotoVMLst;

        public List<UcPhotoViewModel> UcPhotoVMLst {
            get {
                if (__ucPhotoVMLst == null) {
                    __ucPhotoVMLst = new List<UcPhotoViewModel>();
                    __ucPhotoVMLst.Add(UcAgentIDVM);
                    __ucPhotoVMLst.Add(UcAgentPassportVM);
                    __ucPhotoVMLst.Add(UcAgentPhotoVM);
                    __ucPhotoVMLst.Add(UcAgentApplicationVM);
                    __ucPhotoVMLst.Add(UcAgentSignatureVM);
                }
                return __ucPhotoVMLst;
            }
        }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTINFO";
        }

        #endregion public functions
        private void OnNextAgentPhotoCommand() {
            if (__curAgentPhotoIndex + 1 == UcPhotoVMLst.Count)
                __curAgentPhotoIndex = 0;
            else
                __curAgentPhotoIndex++;
            UcPhotoVM = UcPhotoVMLst[__curAgentPhotoIndex];
            RaisePropertyChanged("wNumOfPhoto");
        }

        private void OnPreAgentPhotoCommand() {
            if (__curAgentPhotoIndex - 1 < 0)
                __curAgentPhotoIndex = 4;
            else
                __curAgentPhotoIndex--;
            UcPhotoVM = UcPhotoVMLst[__curAgentPhotoIndex];
            RaisePropertyChanged("wNumOfPhoto");
        }

        #region private functions


        //public async void GetAgentProfile(string pAgentCodeIn) {
        //    GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
        //        AgentCodeIn = pAgentCodeIn
        //    };
        //    GetAgentProfileRp _rtn = await __repository.GetAgentProfileAsync(_rt);
        //    if (_rtn != null) {
        //        AgentProfile = _rtn.wData;
        //    } else {
        //        AgentProfile = null;
        //    }
        //}


        #endregion private functions
    }
}
