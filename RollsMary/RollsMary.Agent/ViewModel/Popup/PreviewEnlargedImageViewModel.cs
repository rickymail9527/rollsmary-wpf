using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace RollsMary.Agent.ViewModel.Popup {
    public class PreviewEnlargedImageViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PreviewEnlargedImageViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PREVIEWENLARGEDIMAGE;
            ModuleTitle = Lang.global_btnPrint;
            SetDtlTitleName(Lang.global_btnPrint);
            Messenger.Default.Register<PreviewEnlargedImageMessage>(this, Set_ViewModelParams);
            WatermarkVisibility = Visibility.Collapsed;
            base.Set_ViewModel();
        }

        #region getter and setter
        public string ImgType { get; set; }
        public string AgentCodeIn { get; set; }
        public string ImgTypeName { get; set; }

        private Visibility _watermarkVisibility;
        public Visibility WatermarkVisibility {
            get { return _watermarkVisibility; }
            set { Set(() => WatermarkVisibility, ref _watermarkVisibility, value); }
        }
        #endregion

        #region ICommands

        private ICommand _printCommand;
        public ICommand PrintCommand {
            get {
                if (_printCommand == null) {
                    _printCommand = new RelayCommand<Visual>(OnPrintCommand);
                }
                return _printCommand;
            }
        }

        private ICommand _downloadCommand;
        public ICommand DownloadCommand {
            get {
                if (_downloadCommand == null) {
                    _downloadCommand = new RelayCommand<Visual>(OnDownloadCommand);
                }
                return _downloadCommand;
            }
        }

        #endregion ICommands

        #region private functions

        private void Set_ViewModelParams(PreviewEnlargedImageMessage _params) {
            ImgType = _params.pImgType;

            if (ImgType == "imgID") {
                ImgTypeName = Lang.txtUploadID;
            } else if (ImgType == "imgPassport") {
                ImgTypeName = Lang.txtUploadPassport;
            } else if (ImgType == "imgPhoto") {
                ImgTypeName = Lang.txtUploadPhoto;
            } else if (ImgType == "imgAppform") {
                ImgTypeName = Lang.txtUploadAppForm;
            } else if (ImgType == "imgSignature") {
                ImgTypeName = Lang.txtUploadSignature;
            }

            if ((_params.pIDCopyExpiry || _params.pAppFormExpiry || _params.pPassportExpiry || _params.pPhotoExpiry || _params.pSignatureExpiry) &&
                ((ImgType == "imgID") || (ImgType == "imgPassport") || (ImgType == "imgPhoto") || (ImgType == "imgAppform") || (ImgType == "imgSignature"))) {
                WatermarkVisibility = Visibility.Visible;
            } else {
                WatermarkVisibility = Visibility.Collapsed;
            }
        }

        private void OnPrintCommand(Visual visual) {
            try {
                PrintDialog dialog = new PrintDialog();
                if (dialog.ShowDialog() == true) {
                    dialog.PrintVisual(visual, string.Empty);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void OnDownloadCommand(Visual visual) {
            //Grid grdImage = visual as Grid;
            //if (grdImage == null) return;
            //var dialog = new SaveFileDialog {
            //    DefaultExt = ".jpg",
            //    Filter = "JPG Images|*.jpg",
            //    FilterIndex = 1
            //};
            //if (dialog.ShowDialog() ?? false) {
            //    WriteableBitmap _wb = new WriteableBitmap((grdImage.Background as ImageBrush).ImageSource as BitmapSource);
            //    MemoryStream _ms = JpgEncode(_wb, 100);
            //    //var bytes = AcsUtils.ToByteArray(new WriteableBitmap(img.Source as BitmapSource));
            //    using (var stream = dialog.OpenFile()) {
            //        var writer = new BinaryWriter(stream);
            //        writer.Write(_ms.ToArray());
            //    }
            //}
        }

        public MemoryStream JpgEncode(WriteableBitmap bitmap, int quality) {
            //Convert the Image to pass into FJCore
            //int width = bitmap.PixelWidth;
            //int height = bitmap.PixelHeight;
            //int bands = 3;

            //byte[][,] raster = new byte[bands][,];

            //for (int i = 0; i < bands; i++) {
            //    raster[i] = new byte[width, height];
            //}

            //for (int row = 0; row < height; row++) {
            //    for (int column = 0; column < width; column++) {
            //        int pixel = bitmap.Pixels[width * row + column];
            //        raster[0][column, row] = (byte)(pixel >> 16);
            //        raster[1][column, row] = (byte)(pixel >> 8);
            //        raster[2][column, row] = (byte)pixel;
            //    }
            //}

            //ColorModel model = new ColorModel { colorspace = ColorSpace.RGB };

            //FluxJpeg.Core.Image img = new FluxJpeg.Core.Image(model, raster);

            ////Encode the Image as a JPEG
            //MemoryStream stream = new MemoryStream();
            //JpegEncoder encoder = new JpegEncoder(img, quality, stream);

            //encoder.Encode();

            ////Move back to the start of the stream
            //stream.Flush();
            //stream.Seek(0, SeekOrigin.Begin);
            //return stream;
            return null;
        }

        #endregion private functions
    }
}
