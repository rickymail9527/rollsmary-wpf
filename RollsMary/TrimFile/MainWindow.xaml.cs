using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Linq;
using System.Threading;
using System.Windows;
using TrimFile.DataContext;

namespace TrimFile {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class MainWindow : Window {
        public Int64 RunningRowID = 0;
        public MainWindow() {
            InitializeComponent();

            tbMsg.Text = "RowId".PadLeft(20) + "\t" + "Time".PadLeft(20) + "\t" + "OriDataLength".PadLeft(30) + "\t" + "NewDataLength".PadLeft(30);
        }

        public List<GetDocumentLstForTrimmingResult> GetDocumentLstForTrimming(string pCategory) {
            try {
                List<GetDocumentLstForTrimmingResult> _result = new List<GetDocumentLstForTrimmingResult>();
                using (RollsMary_DocDataContext _dc = new RollsMary_DocDataContext()) {
                    _dc.CommandTimeout = 1000;
                    _result = _dc.GetDocumentLstForTrimming(pCategory, RunningRowID).ToList();
                }
                return _result;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDocumentLstForTrimmingResult> SetDocumentForTrimming(Int64 pRowID, System.Data.Linq.Binary pFileData) {
            try {
                List<GetDocumentLstForTrimmingResult> _result = new List<GetDocumentLstForTrimmingResult>();
                using (RollsMary_DocDataContext _dc = new RollsMary_DocDataContext()) {
                    _dc.SetDocumentForTrimming(pRowID, pFileData);
                }
                return _result;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        private void btnRun_Click(object sender, RoutedEventArgs e) {
            var _rtnList = GetDocumentLstForTrimming("AGENT");
            if (_rtnList.Any()) {
                foreach (GetDocumentLstForTrimmingResult _item in _rtnList) {
                    Byte[] _newImage = new byte[] { };
                    if (ResampleImageToStandardResolution(_item.wFileData.ToArray(), ref _newImage)) {
                        tbMsg.Text += string.Format("{0} \t {1} \t {2} \t {3}\n", _item.RowID.ToString().PadLeft(20), DateTime.Now.ToString("yyyy-mm-dd HH:mm:ss "), _item.wFileData.Length.ToString().PadLeft(30), _newImage.LongLength.ToString().PadLeft(30));

                        SetDocumentForTrimming(_item.RowID, new System.Data.Linq.Binary(_newImage));
                    }
                }
            }
            if (_rtnList.Count >= 3) {
                RunningRowID = _rtnList.Select(q => q.RowID).Max();
                Thread.Sleep(2000);
                btnRun_Click(sender, e);
            } else {
                tbMsg.Text += " --- Done --- ";
            }
        }

        private bool ResampleImageToStandardResolution(byte[] imageByteAry, ref byte[] resampledByteAry) {
            try {
                MemoryStream _memStream = new MemoryStream(imageByteAry);
                Image _fullsizeImage = Image.FromStream(_memStream);
                int _longSide = Math.Max(_fullsizeImage.Height, _fullsizeImage.Width);
                double _ratio = (_longSide >= 1200) ? (1200 / (double)_longSide) : 1.0;
                int newWidth = (int)(_fullsizeImage.Width * _ratio);
                int newHeight = (int)(_fullsizeImage.Height * _ratio);

                var destRect = new Rectangle(0, 0, newWidth, newHeight);
                var destImage = new Bitmap(newWidth, newHeight);

                destImage.SetResolution(_fullsizeImage.HorizontalResolution, _fullsizeImage.VerticalResolution);

                using (var graphics = Graphics.FromImage(destImage)) {
                    graphics.CompositingMode = CompositingMode.SourceCopy;
                    graphics.CompositingQuality = CompositingQuality.HighQuality;
                    graphics.InterpolationMode = InterpolationMode.HighQualityBicubic;
                    graphics.SmoothingMode = SmoothingMode.HighQuality;
                    graphics.PixelOffsetMode = PixelOffsetMode.HighQuality;

                    using (var wrapMode = new ImageAttributes()) {
                        wrapMode.SetWrapMode(WrapMode.TileFlipXY);
                        graphics.DrawImage(_fullsizeImage, destRect, 0, 0, _fullsizeImage.Width, _fullsizeImage.Height, GraphicsUnit.Pixel, wrapMode);
                    }
                }

                resampledByteAry = ImageToByteArray(destImage);
                return (imageByteAry.LongLength * 0.8) >= resampledByteAry.LongLength;
            } catch {
                resampledByteAry = imageByteAry;
                return false;
            }
        }

        private byte[] ImageToByteArray(System.Drawing.Image imageIn) {
            using (var ms = new MemoryStream()) {
                imageIn.Save(ms, System.Drawing.Imaging.ImageFormat.Gif);
                return ms.ToArray();
            }
        }
    }
}
