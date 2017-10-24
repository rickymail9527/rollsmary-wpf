using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Share.Global.Constants;
using System;
using System.IO;
using System.Windows.Input;
using System.Windows.Media.Imaging;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcPhotoUploadViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcPhotoUploadViewModel>(TypeKey);
        }

        #region private properties
        private string _wTitle;
        public string wTitle {

            get { return _wTitle; }
            set { Set(() => wTitle, ref _wTitle, value); }
        }

        private string _wFilePath;
        public string wFilePath {

            get { return _wFilePath; }
            set { Set(() => wFilePath, ref _wFilePath, value); }
        }


        private bool _IsFilePathEnabled = false;
        public bool IsFilePathEnabled {

            get { return _IsFilePathEnabled; }
            set { Set(() => IsFilePathEnabled, ref _IsFilePathEnabled, value); }
        }


        private BitmapImage _wPhoto;
        public BitmapImage wPhoto {
            get { return _wPhoto; }
            set {
                Set(() => wPhoto, ref _wPhoto, value);
            }
        }

        private byte[] _wBytePhoto;
        public byte[] wBytePhoto {
            get { return _wBytePhoto; }
            set {
                Set(() => wBytePhoto, ref _wBytePhoto, value);
            }
        }


        private string _wFileName;
        public string wFileName {
            get { return _wFileName; }
            set {
                Set(() => wFileName, ref _wFileName, value);
            }
        }


        private string _wFileExt;
        public string wFileExt {
            get { return _wFileExt; }
            set {
                Set(() => wFileExt, ref _wFileExt, value);
            }
        }

        public bool NewPhoto = false;

        private bool _isResize = true;
        public bool isResize {
            get { return _isResize; }
            set { Set(() => isResize, ref _isResize, value); }
        }

        private ICommand _UploadFileCommand;
        public ICommand UploadFileCommand {
            get {
                if (_UploadFileCommand == null) {
                    _UploadFileCommand = new RelayCommand(() => OnUploadFileCommand());
                }
                return _UploadFileCommand;
            }
        }
        #endregion private properties

        //Constructor
        public UcPhotoUploadViewModel() {

        }

        #region getters and setters


        #endregion getters and setters

        #region public functions

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UC_PhotoUpload";
        }

        #endregion public functions


        #region private function
        private void OnUploadFileCommand() {
            OpenFileDialog _fileDialog = new OpenFileDialog();
            _fileDialog.Filter = "Image Files|*.jpg;*.jpeg;*.png";
            var ret = _fileDialog.ShowDialog();
            if (ret != null && ret.Value) {
                var bi = new BitmapImage();

                var _url = new Uri(_fileDialog.FileName, UriKind.Absolute);
                wPhoto = new BitmapImage(_url);
                byte[] _bytes = File.ReadAllBytes(_fileDialog.FileName);//new byte[_fs.Length];
                wBytePhoto = _bytes;
                wFileName = Path.GetFileNameWithoutExtension(_fileDialog.FileName);
                wFileExt = Path.GetExtension(_fileDialog.FileName);
                wFileExt = wFileExt.Trim('.');
                NewPhoto = true;
                wFilePath = _fileDialog.FileName;
                //System.Windows.Controls.Image _image = new System.Windows.Controls.Image();
                // _image.Source = wPhoto;

                if (isResize) {
                    int _longSide = Math.Max(wPhoto.PixelHeight, wPhoto.PixelWidth);
                    double _ratio = (_longSide >= ConstantString.IMAGERESOLUTION) ? (ConstantString.IMAGERESOLUTION / _longSide) : 1;
                    wPhoto.DecodePixelHeight = (int)(wPhoto.PixelHeight * _ratio);
                    wPhoto.DecodePixelWidth = (int)(wPhoto.PixelWidth * _ratio);
                    //wPhoto.EndInit();

                    byte[] data;
                    JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                    encoder.Frames.Add(BitmapFrame.Create(wPhoto));
                    using (MemoryStream ms = new MemoryStream()) {
                        encoder.Save(ms);
                        data = ms.ToArray();
                        wBytePhoto = data;
                    }
                }
                //if (IsAutoSave) {
                //    SaveFile();
                //}
            }
        }


        #endregion
        public void ReSet() {

            wFilePath = "";
            wBytePhoto = null;
            wPhoto = null;


        }

    }


}
