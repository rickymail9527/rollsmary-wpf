using System.Drawing;
using System.Drawing.Imaging;
using System.IO;

namespace RollsMary.Share.CRM.Helper {
    public static class ImageUtil {
        /// <summary> 
        /// 生成缩略图重载方法1，返回缩略图的Image对象 
        /// </summary> 
        /// <param name="size">缩略图的宽度</param> 
        /// <param name="height">缩略图的高度</param> 
        /// <returns>缩略图的Image对象</returns> 
        public static byte[] GetThumbnailImage(byte[] fileBuffer, double size) {
            using (var inStream = new MemoryStream(fileBuffer)) {
                using (var inImage = Image.FromStream(inStream)) {
                    var _width = inImage.Size.Width > size ? size : inImage.Size.Width;
                    var _height = inImage.Size.Width > size ? (size / inImage.Size.Width) * inImage.Size.Height : inImage.Size.Height;

                    //用指定的大小和格式初始化Bitmap类的新实例 
                    using (var bitmap = new Bitmap((int)_width, (int)_height, PixelFormat.Format32bppArgb)) {
                        //从指定的Image对象创建新Graphics对象 
                        using (var graphics = Graphics.FromImage(bitmap)) {
                            //清除整个绘图面并以透明背景色填充 
                            graphics.Clear(Color.Transparent);
                            //在指定位置并且按指定大小绘制原图片对象 
                            graphics.DrawImage(inImage, new Rectangle(0, 0, (int)_width, (int)_height));

                            using (var outStream = new MemoryStream()) {
                                bitmap.Save(outStream, inImage.RawFormat);

                                return outStream.GetBuffer();
                            }
                        }
                    }
                }
            }
        }
    }
}
