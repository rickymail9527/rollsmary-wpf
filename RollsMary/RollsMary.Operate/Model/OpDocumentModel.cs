

using RollsMary.Operate.ViewModel.UserControls;

namespace RollsMary.Operate.Model {
    public class OpDocumentModel : Operate.OperateDbService.GetDocumentByCategoryTypeResult {
        private string _wIsNew;
        public string wIsNew {
            get { return _wIsNew; }
            set {
                _wIsNew = value;
                RaisePropertyChanged("wIsNew");
            }
        }



        private UcOpPhotoViewModel _UcPhotoViewModel;
        public UcOpPhotoViewModel UcPhotoViewModel {
            get {
                if (_UcPhotoViewModel == null) {
                    _UcPhotoViewModel = new UcOpPhotoViewModel(null, "OPERATETRAND_FACE", "eOperateTran", null, "PHOTO");
                    _UcPhotoViewModel.isVisReadOnly = System.Windows.Visibility.Collapsed;
                    _UcPhotoViewModel.ucPhotoWidth = "100";
                    _UcPhotoViewModel.ucPhotoHeight = "100";
                    _UcPhotoViewModel.borderThickness = 0;
                    _UcPhotoViewModel.IsAutoSave = false;
                }
                return _UcPhotoViewModel;
            }
            set {
                _UcPhotoViewModel = value;
                RaisePropertyChanged("UcPhotoViewModel");
            }
        }
    }
}
