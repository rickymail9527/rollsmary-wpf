using RollsMary.WebApi.OpAPIPage.Model;
using System;
using System.Collections.Generic;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace RollsMary.WebApi.OpAPIPage.Helper {
    public static class OpApiPageUtil {

        public static byte[] GetCustImage(string pCustName, List<OpApiCustListModel> pCustList, List<OpApiCustBetTranModel> pCustBetTranList, Byte[] pCustPhoto) {
            byte[] _rtn = null;
            try {

                BitmapImage _photo = new BitmapImage();
                if (pCustPhoto != null) {
                    BitmapImage _image = new BitmapImage();
                    using (var _ms = new MemoryStream(pCustPhoto)) {
                        _image.BeginInit();
                        _image.CacheOption = BitmapCacheOption.OnLoad; // here
                        _image.StreamSource = _ms;
                        _image.EndInit();
                    }

                    _photo = _image;
                }

                int _height = SetHeight(pCustList.Count, pCustBetTranList.Count);
                CustPageView _ops = new CustPageView();
                _ops.InitCustData(pCustName, pCustList, pCustBetTranList, _photo, _height);
                _ops.WindowState = WindowState.Minimized;
                _ops.Show();

                _rtn = SaveCanvasNew(_ops.cavMain, true, @"D:\Test2\1.jpg");
                _ops.Close();
            } catch (Exception ex) {

                throw;
            }
            return _rtn;
        }
        public static void SaveWindow(UserControl window, int dpi, string filename) {

            var rtb = new RenderTargetBitmap(
                (int)window.Width, //width 
                (int)window.Width, //height 
                dpi, //dpi x 
                dpi, //dpi y 
                PixelFormats.Pbgra32 // pixelformat 
                );
            rtb.Render(window);

            SaveRTBAsPNG(rtb, filename);

        }

        public static void SaveCanvas(Window window, Canvas canvas, int dpi, string filename) {
            Size size = new Size(canvas.ActualHeight, canvas.ActualHeight);
            canvas.Measure(size);
            //canvas.Arrange(new Rect(size));

            var rtb = new RenderTargetBitmap(
                (int)canvas.ActualHeight, //width 
                (int)canvas.ActualHeight, //height 
                dpi, //dpi x 
                dpi, //dpi y 
                PixelFormats.Pbgra32 // pixelformat 
                );
            rtb.Render(canvas);

            SaveRTBAsPNG(rtb, filename);
        }


        public static byte[] SaveCanvasNew(Canvas pCanvas, bool pIsDemoLogFile, string filename) {

            RenderTargetBitmap _renderBitmap = new RenderTargetBitmap(
                        (int)pCanvas.ActualWidth, (int)pCanvas.ActualHeight,
                         96d, 96d, PixelFormats.Pbgra32);
            // needed otherwise the image output is black
            pCanvas.Measure(new Size((int)pCanvas.ActualWidth, (int)pCanvas.ActualHeight));
            pCanvas.Arrange(new Rect(new Size((int)pCanvas.ActualWidth, (int)pCanvas.ActualHeight)));

            _renderBitmap.Render(pCanvas);
            BitmapEncoder _imageEncoder = new JpegBitmapEncoder();

            _imageEncoder.Frames.Add(BitmapFrame.Create(_renderBitmap));

            if (pIsDemoLogFile) {
                BitmapEncoder _imageEncoder2 = new JpegBitmapEncoder();

                _imageEncoder2.Frames.Add(BitmapFrame.Create(_renderBitmap));
                using (System.IO.FileStream file = System.IO.File.Create(filename)) {
                    _imageEncoder2.Save(file);

                }
            }

            using (MemoryStream _memStream = new MemoryStream()) {
                _imageEncoder.Save(_memStream);
                return _memStream.ToArray();
            }
        }

        private static void SaveRTBAsPNG(RenderTargetBitmap bmp, string filename) {
            var enc = new System.Windows.Media.Imaging.JpegBitmapEncoder();
            enc.Frames.Add(System.Windows.Media.Imaging.BitmapFrame.Create(bmp));

            using (var stm = System.IO.File.Create(filename)) {
                enc.Save(stm);
            }
        }

        private static int SetHeight(int pCustCount, int pTranCount) {
            int _height = 500;
            int _custH;
            int _tranH;

            _custH = 400 + 19 * pCustCount;
            _tranH = 35 + 100 * pTranCount;
            return _height = _custH > _tranH ? _custH : _tranH;
        }

    }
}
