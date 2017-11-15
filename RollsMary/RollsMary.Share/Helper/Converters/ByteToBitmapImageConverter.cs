using System;
using System.Globalization;
using System.IO;
using System.Windows.Data;
using System.Windows.Media.Imaging;

namespace RollsMary.Share.Helper.Converters {

    /// <summary>
    /// Boolean to visibility converter
    /// </summary>
    public class ByteToBitmapImageConverter : IValueConverter {

        public BitmapImage ConvertByteArrayToBitMapImage(byte[] imageByteArray) {
            BitmapImage _img = new BitmapImage();
            if (imageByteArray == null || imageByteArray.Length <= 0)
                //return _img;
                return null;

            using (MemoryStream memStream = new MemoryStream(imageByteArray)) {
                _img.BeginInit();
                _img.StreamSource = memStream;
                _img.CacheOption = BitmapCacheOption.OnLoad;
                _img.EndInit();
                _img.Freeze();
            }

            return _img;
        }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            BitmapImage img = new BitmapImage();
            if (value != null) {
                img = this.ConvertByteArrayToBitMapImage(value as byte[]);
            }
            return img;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            //BitmapImage _bi = (BitmapImage)value;

            //int _longSide = Math.Max(_bi.PixelHeight, _bi.PixelWidth);
            //float _ratio = (_longSide >= 100) ? (100 / _longSide) : 1;
            //WriteableBitmap _resized = new WriteableBitmap(Convert.ToInt32((_bi.PixelWidth * _ratio)), Convert.ToInt32(Math.Round(_bi.PixelHeight * _ratio)));
            //_resized.SetSource(_fileDialog.File.OpenRead());

            //System.IO.FileStream _fs = ((BitmapImage)value);
            //byte[] ImageData = new byte[_fs.Length];
            //_fs.Read(ImageData, 0, System.Convert.ToInt32(_fs.Length));
            //return ImageData;
            return value;
        }
    }
}