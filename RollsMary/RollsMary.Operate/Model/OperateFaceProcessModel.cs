using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.ViewModel.UserControls;
using RollsMary.Share.Models;
using RollsMary.Share.Models.Operate;
using System.Collections.Generic;
using System.ComponentModel;

namespace RollsMary.Operate.Model {
    public class OperateFaceProcessModel : ModelBase, INotifyPropertyChanged {

        public OpFaceModel _opFaceModel { get; set; }
        public List<OpFaceModel> opFaceLst { get; set; }

        public List<GetCustomerMappingByCustRIDResult> customerMappingLst { get; set; }

        private UcOpPhotoViewModel _UcOpPhotoViewModel;
        public UcOpPhotoViewModel UcOpPhotoViewModel {
            get {
                if (_UcOpPhotoViewModel == null) {
                    _UcOpPhotoViewModel = new UcOpPhotoViewModel(null, "OPERATETRAND_FACE", "eOperateTran", null, "PHOTO");
                    _UcOpPhotoViewModel.isVisReadOnly = System.Windows.Visibility.Collapsed;
                    _UcOpPhotoViewModel.ucPhotoWidth = "100";
                    _UcOpPhotoViewModel.ucPhotoHeight = "100";
                    _UcOpPhotoViewModel.wBytePhoto = _opFaceModel.ImageArray;
                    _UcOpPhotoViewModel.borderThickness = 0;
                }
                return _UcOpPhotoViewModel;
            }
            set {
                _UcOpPhotoViewModel = value;
                RaisePropertyChanged("UcOpPhotoViewModel");
            }
        }

        public event System.ComponentModel.PropertyChangedEventHandler PropertyChanged;
        protected void RaisePropertyChanged(string propertyName) {
            System.ComponentModel.PropertyChangedEventHandler propertyChanged = this.PropertyChanged;
            if ((propertyChanged != null)) {
                propertyChanged(this, new System.ComponentModel.PropertyChangedEventArgs(propertyName));
            }
        }

    }
}
