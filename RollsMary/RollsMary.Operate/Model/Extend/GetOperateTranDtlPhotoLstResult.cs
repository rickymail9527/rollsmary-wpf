namespace RollsMary.Operate.OperateDbService {
    public partial class GetOperateTranDtlPhotoLstResult {
        private string _wIsNew;
        public string wIsNew {
            get { return _wIsNew; }
            set {
                _wIsNew = value;
                RaisePropertyChanged("wIsNew");
            }
        }

        private byte[] _wFileDataByte;
        public byte[] wFileDataByte {
            get { return _wFileDataByte; }
            set {
                _wFileDataByte = value;
                RaisePropertyChanged("_wFileDataByte");
            }
        }

        private ViewModel.UserControls.UcOpPhotoViewModel _UcOpPhotoViewModel;
        public ViewModel.UserControls.UcOpPhotoViewModel UcOpPhotoViewModel {
            get {
                if (_UcOpPhotoViewModel == null) {
                    _UcOpPhotoViewModel = new ViewModel.UserControls.UcOpPhotoViewModel(null, "OPERATETRANDTL", "EOPERATETRANDTLPHOTO", null, null);
                    _UcOpPhotoViewModel.isVisReadOnly = System.Windows.Visibility.Collapsed;
                    _UcOpPhotoViewModel.ucPhotoWidth = "180";
                    _UcOpPhotoViewModel.ucPhotoHeight = "130";
                    _UcOpPhotoViewModel.borderThickness = 0;
                }
                return _UcOpPhotoViewModel;
            }
            set {
                _UcOpPhotoViewModel = value;
                RaisePropertyChanged("UcOpPhotoViewModel");
            }
        }
    }
}
