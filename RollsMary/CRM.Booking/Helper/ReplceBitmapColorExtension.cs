using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Globalization;
using System.IO;
using System.Windows.Data;
using System.Windows.Markup;
using System.Windows.Media.Imaging;

namespace CRM.Booking.Helper {
    public sealed class ReplceBitmapColorExtension : MarkupExtension, IValueConverter {
        public Color Color { get; set; }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            var bitmapImage = value as BitmapImage;
            if (bitmapImage != null) {
                using (var bitmap = BitmapSourceToBitmap(bitmapImage)) {
                    ReplaceBitmapColor(bitmap, this.Color);
                    return BitmapToBitmapSource(bitmap, ImageFormat.Png);
                }
            }

            return null;
        }

        private Bitmap BitmapSourceToBitmap(BitmapSource bitmapSource) {
            var bitmap = new Bitmap(bitmapSource.PixelWidth, bitmapSource.PixelHeight, PixelFormat.Format32bppPArgb);

            BitmapData bitmapData = bitmap.LockBits(new Rectangle(Point.Empty, bitmap.Size), ImageLockMode.WriteOnly, PixelFormat.Format32bppPArgb);

            bitmapSource.CopyPixels(System.Windows.Int32Rect.Empty, bitmapData.Scan0, bitmapData.Height * bitmapData.Stride, bitmapData.Stride);
            bitmap.UnlockBits(bitmapData);

            return bitmap;
        }

        private BitmapSource BitmapToBitmapSource(Bitmap bitmap, ImageFormat format) {
            var ms = new MemoryStream();
            bitmap.Save(ms, format);

            var bitmapImage = new BitmapImage();
            bitmapImage.BeginInit();
            bitmapImage.StreamSource = ms;
            bitmapImage.CacheOption = BitmapCacheOption.OnLoad;
            bitmapImage.EndInit();
            bitmapImage.Freeze();

            return bitmapImage;
        }

        private void ReplaceBitmapColor(Bitmap bitmap, Color newColor) {
            Color oldColor;
            int width = bitmap.Width;
            int height = bitmap.Height;
            for (int x = 0; x < width; x++) {
                for (int y = 0; y < height; y++) {
                    //获取像素的RGB颜色值
                    oldColor = bitmap.GetPixel(x, y);
                    //设置像素的RGB颜色值
                    //bitmap.SetPixel(x, y, Color.FromArgb(color.A, 0xd8, 0x80, 0x82));
                    //bitmap.SetPixel(x, y, Color.FromArgb(oldColor.A, 0x8c, 0xbe, 0x5c));
                    bitmap.SetPixel(x, y, Color.FromArgb(oldColor.A, newColor.R, newColor.G, newColor.B));
                }
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }
}
