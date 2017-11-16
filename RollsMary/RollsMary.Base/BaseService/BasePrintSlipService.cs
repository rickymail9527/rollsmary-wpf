using QRCoder;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Drawing;
using System.Drawing.Printing;
using System.Printing;
using System.Windows.Controls;
using System.Windows.Media;

namespace RollsMary.Base.ViewModel {

    public partial class ViewModelBase : GalaSoft.MvvmLight.ViewModelBase, IDisposable {

        public void BasePrintSlip(object ctl, string visualName, string printFileName, string printerName = "") {
            Visual visualControl = SearchVisualControl(ctl, visualName);
            PrintDialog printDlg = new PrintDialog();
            var ps = new PrintServer();

            PrintQueueCollection printQueue = ps.GetPrintQueues(
                                    new[]
                                    {
                                        EnumeratedPrintQueueTypes.Connections,
                                        EnumeratedPrintQueueTypes.Local
                                    });
            PrinterSettings printer = new PrinterSettings();
            printer.PrinterName = printerName;
            if (printer.IsValid) {
                if (!string.IsNullOrEmpty(printerName)) {
                    PrintServer localPS = new PrintServer(@"\\" + Environment.MachineName);
                    PrintQueue printer1 = localPS.GetPrintQueue(printerName);
                    printDlg.PrintQueue = printer1;
                }

                printDlg.PrintVisual(visualControl, printFileName);
            } else
                ShowMessage(DialogType.Error, Lang.global_msgInfoPrinterSettingNotFound);
        }

        public void BasePrintSlip(string PrintText, string printerName = "") {
            PrintDocument p = new PrintDocument();

            PrinterSettings printer = new PrinterSettings();
            printer.PrinterName = printerName;

            p.PrintPage += delegate (object sender1, PrintPageEventArgs e1) {
                e1.Graphics.DrawString(PrintText, new Font("Noto Sans S Chinese Light", 10), new SolidBrush(System.Drawing.Color.Black), new RectangleF(0, 0, p.DefaultPageSettings.PrintableArea.Width, p.DefaultPageSettings.PrintableArea.Height));

            };

            try {

                if (printer.IsValid) {
                    p.PrinterSettings = printer;
                }

                p.Print();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoPrinterSettingNotFound);
            }
        }

        public void BasePrintSlipWithQRCode(string PrintText, QRCode qrc, string Agent, string printerName = "") {
            PrintDocument p = new PrintDocument();

            PrinterSettings printer = new PrinterSettings();
            printer.PrinterName = printerName;

            p.PrintPage += delegate (object sender1, PrintPageEventArgs e1) {
                var sizeF = e1.Graphics.MeasureString(PrintText, new Font("Noto Sans S Chinese Light", 10));

                e1.Graphics.DrawString(PrintText, new Font("Noto Sans S Chinese Light", 10), new SolidBrush(System.Drawing.Color.Black), new RectangleF(0, 0, p.DefaultPageSettings.PrintableArea.Width, p.DefaultPageSettings.PrintableArea.Height));
                var bitmapImg = qrc.GetGraphic(4);
                e1.Graphics.DrawImage(bitmapImg, new PointF(0, sizeF.IsEmpty ? 0 : sizeF.Height));
                e1.Graphics.DrawString(Agent, new Font("Noto Sans S Chinese Light", 20), new SolidBrush(System.Drawing.Color.Black), new RectangleF(0, bitmapImg.Height + (sizeF.IsEmpty ? 0 : sizeF.Height), p.DefaultPageSettings.PrintableArea.Width, p.DefaultPageSettings.PrintableArea.Height));
            };

            try {

                if (printer.IsValid) {
                    p.PrinterSettings = printer;
                }

                p.Print();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoPrinterSettingNotFound);
            }
        }
    }
}