using RollsMary.Operate.ViewModel.UserControls;
using RollsMary.Share.Models;
using System;

namespace RollsMary.Operate.Model {

    public class PopuOpIdentifyFaceCustModel : ModelBase {

        public string wCustCName { get; set; }
        public Guid? wFaceGroupGuid { get; set; }
        /// <summary>
        ///wRefNo = PersonIdentity.name
        /// </summary>
        public string wRefNo { get; set; }

        /// <summary>
        /// 客人RID
        /// </summary>
        public long wCustomerRID { get; set; }
        /// <summary>
        /// 對應eOperateTran.RowID，可以根據此RowID，
        /// 從eDocument找出圖片
        /// </summary>
        public long wOperateTranRID { get; set; }

        private UcOpPhotoViewModel _UcOpPhotoViewModel;
        public UcOpPhotoViewModel UcOpPhotoViewModel {
            get {
                if (_UcOpPhotoViewModel == null) {
                    _UcOpPhotoViewModel = new UcOpPhotoViewModel(null, "OPERATETRAND_FACE", "eOperateTran", null, null);
                    _UcOpPhotoViewModel.isVisReadOnly = System.Windows.Visibility.Collapsed;
                    _UcOpPhotoViewModel.ucPhotoWidth = "100";
                    _UcOpPhotoViewModel.ucPhotoHeight = "100";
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