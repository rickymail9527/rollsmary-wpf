using GalaSoft.MvvmLight.Command;
using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Service;
using RollsMary.Base.Model;
using RollsMary.Base.View.UserControls;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Accounting.ViewModel.Popup {
    public class ActionVouImageViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ActionVouImageViewModel>(TypeKey);
        }

        #region private properties

        IAccountingRepository __repository = new AccountingRepository();

        #endregion private properties

        #region constructor

        public ActionVouImageViewModel() {

        }

        #endregion constructor

        #region getter and setter

        private bool _IsManage = false;
        public bool IsManage {
            get {
                return _IsManage;
            }
            set {
                Set(() => IsManage, ref _IsManage, value);
            }
        }

        private ObservableCollection<GetGlVouImageListResult> _VouImageLst;
        public ObservableCollection<GetGlVouImageListResult> VouImageLst {
            get {
                return _VouImageLst;
            }
            set {
                Set(() => VouImageLst, ref _VouImageLst, value);
            }
        }

        #endregion getter and setter

        #region ICommand

        private ICommand _DeleteCommand;
        public ICommand DeleteCommand {
            get {
                if (_DeleteCommand == null) {
                    _DeleteCommand = new RelayCommand<object>(DeleteImage);
                }
                return _DeleteCommand;
            }
        }

        private ICommand _ViewImageCommand;
        public ICommand ViewImageCommand {
            get {
                if (_ViewImageCommand == null) {
                    _ViewImageCommand = new RelayCommand<object>(ViewImage);
                }
                return _ViewImageCommand;
            }
        }

        #endregion ICommand

        #region public function

        public override void Set_ViewModel() {
            TitleName = Lang.txtImageManage;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn.bData is List<GetGlVouImageListResult>) {
                List<GetGlVouImageListResult> _vouImage = ParamIn.bData as List<GetGlVouImageListResult>;
                VouImageLst = new ObservableCollection<GetGlVouImageListResult>(_vouImage);

                IsManage = (ParamIn.bActionType == ActionType.EDIT) ? true : false;

            }
            base.Preload();
        }

        #endregion public function

        #region private function

        private async void DeleteImage(object pData) {

            try {
                if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                    IsBusy = true;
                    GetGlVouImageListResult _current = pData as GetGlVouImageListResult;
                    SetGlVouImageRt _rt = new SetGlVouImageRt {
                        bActionType = 'D',
                        bMainCompNo = LoginInfo.wCompNo,
                        wLst = (new List<GetGlVouImageListResult> { _current }).ToArray(),
                    };
                    OnlyMsgRp _rp = await __repository.SetGlVouImage(_rt);
                    if (_rp.msg == "OK") {
                        if (_current != null && VouImageLst.Contains(_current)) {
                            VouImageLst.Remove(_current);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + _rp.msg);
                    }
                }

            } finally {
                IsBusy = false;
            }
        }

        private async void ViewImage(object pData) {
            GetGlVouImageListResult _current = pData as GetGlVouImageListResult;
            List<byte[]> imageList = new List<byte[]>();
            foreach (GetGlVouImageListResult glVouImage in VouImageLst) {
                imageList.Add(Convert.FromBase64String(glVouImage.wData ?? ""));
            }

            UploadFileModel _uploadFileModel = new UploadFileModel() {
                wByteFile = Convert.FromBase64String(_current.wData ?? ""),
                pAllByteFiles = imageList,
                pCurrentPosition = VouImageLst.IndexOf(_current),
                bActionType = ParamIn.bActionType
            };

            if (CreatePopup(typeof(UcPhotoEnlargeView), "", _uploadFileModel, true, ActionType.EDIT)) {
                IsBusy = true;
                _current.wData = Convert.ToBase64String(_uploadFileModel.wByteFile);
                SetGlVouImageRt _rt = new SetGlVouImageRt {
                    bActionType = 'U',
                    bMainCompNo = LoginInfo.wCompNo,
                    wLst = (new List<GetGlVouImageListResult> { _current }).ToArray(),
                };
                OnlyMsgRp _rp = await __repository.SetGlVouImage(_rt);
                if (_rp.msg == "OK") {
                    //if (_current != null && VouImageLst.Contains(_current)) {
                    //    VouImageLst.Remove(_current);
                    //}
                    //圖片用的是Extend wImageByteArray，通知不了頁面，所以用了以下方法.
                    if (VouImageLst != null) {
                        int _index = VouImageLst.IndexOf(_current);
                        if (_index >= 0) {
                            VouImageLst.RemoveAt(_index);
                            VouImageLst.Insert(_index, _current);
                        }
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _rp.msg);
                }
                IsBusy = false;
            }
        }

        #endregion
    }
}
