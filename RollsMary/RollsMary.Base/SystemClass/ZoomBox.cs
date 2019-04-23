using System;
using System.Collections.Generic;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Controls.Primitives;
using System.Windows.Input;
using System.Windows.Media;
using System.Linq;

namespace RollsMary.Base.SystemClass {

    public class ZoomBox : Control {
        private Thumb __zoomThumb;
        private Canvas __zoomCanvas;
        private Slider __zoomSlider;

        private Point __pt1;
        private Point __pt2;
        private Int32 firstId;


        private Dictionary<int, DateTime> __touchIDDict = new Dictionary<int, DateTime>();
        private double __oriMoveDist = 0;

        public static readonly DependencyProperty ScaleTransformProperty =
          DependencyProperty.Register("ScaleTransform", typeof(ScaleTransform), typeof(ZoomBox));

        public ScaleTransform ScaleTransform {
            get { return (ScaleTransform)GetValue(ScaleTransformProperty); }
            set { SetValue(ScaleTransformProperty, value); }
        }

        public static readonly DependencyProperty ScrollViewerProperty =
           DependencyProperty.Register("ScrollViewer", typeof(ScrollViewer), typeof(ZoomBox));

        public ScrollViewer ScrollViewer {
            get { return (ScrollViewer)GetValue(ScrollViewerProperty); }
            set { SetValue(ScrollViewerProperty, value); }
        }

        public static readonly DependencyProperty DesignerCanvasProperty =
            DependencyProperty.Register("DesignerCanvas", typeof(DesignerCanvas), typeof(ZoomBox),
                new FrameworkPropertyMetadata(null,
                    new PropertyChangedCallback(OnDesignerCanvasChanged)));

        public DesignerCanvas DesignerCanvas {
            get { return (DesignerCanvas)GetValue(DesignerCanvasProperty); }
            set {
                SetValue(DesignerCanvasProperty, value);
            }
        }

        private void DesignerCanvas_TouchDown(object sender, System.Windows.Input.TouchEventArgs e) {
            if (DesignerCanvas != null) {
                __oriMoveDist = 0;
                // DesignerCanvas.Children.Clear();
                e.TouchDevice.Capture(DesignerCanvas);

                // Record the ID of the first touch point if it hasn't been recorded.
                //if (firstId == -1) {
                //    firstId = e.TouchDevice.Id;
                //}

                List<int> _idList = __touchIDDict.Where(w => DateTime.Now > w.Value.AddSeconds(1)).Select(s => s.Key).ToList();

                foreach (int _id in _idList) {
                    __touchIDDict.Remove(_id);
                }

                if (!__touchIDDict.ContainsKey(e.TouchDevice.Id))
                    __touchIDDict.Add(e.TouchDevice.Id, DateTime.Now);

                if(__touchIDDict.Count() == 1) {
                    var tp = e.GetTouchPoint(DesignerCanvas);
                    __pt1.X = tp.Position.X;
                    __pt1.Y = tp.Position.Y;
                    firstId = e.TouchDevice.Id;
                }
            }
        }

        private void DesignerCanvas_TouchMove(object sender, System.Windows.Input.TouchEventArgs e) {
            if (DesignerCanvas != null) {
                //Dim when draging child
                if (DesignerCanvas.Opacity < 1)
                    return;

                var tp = e.GetTouchPoint(DesignerCanvas);

                if (e.TouchDevice.Id == firstId) {
                    Point _oriPoint = new Point();
                    _oriPoint.X = __pt1.X;
                    _oriPoint.Y = __pt1.Y;

                    __pt1.X = tp.Position.X;
                    __pt1.Y = tp.Position.Y;

                    if (__touchIDDict.Count() == 1) {
                        double _dX = (_oriPoint.X - __pt1.X) * ScaleTransform.ScaleX;
                        double _dY = (_oriPoint.Y - __pt1.Y) * ScaleTransform.ScaleY;

                        if (Math.Sqrt(Math.Pow(_dX, 2) + Math.Pow(_dY, 2)) > 10) {
                            //double scale, xOffset, yOffset;
                            //InvalidateScale(out scale, out xOffset, out yOffset);
                            ScrollViewer.ScrollToHorizontalOffset(ScrollViewer.HorizontalOffset + _dX);
                            ScrollViewer.ScrollToVerticalOffset(ScrollViewer.VerticalOffset + _dY);
                        }
                    }
                }
                else if (e.TouchDevice.Id != firstId) {
                    __pt2.X = tp.Position.X;
                    __pt2.Y = tp.Position.Y;

                    double _dX = (__pt1.X - __pt2.X) * ScaleTransform.ScaleX;
                    double _dY = (__pt1.Y - __pt2.Y) * ScaleTransform.ScaleY;
                    double __dist = Math.Sqrt((_dX * _dX) + (_dY * _dY));

                    if (__oriMoveDist != 0) {
                        if (Math.Abs(__dist - __oriMoveDist) > 8) {
                            double _scale = (__dist > __oriMoveDist) ? 1.03 : (1 / 1.03);
                            ScaleTransform.ScaleX *= _scale;
                            ScaleTransform.ScaleY *= _scale;
                        }
                    }

                    __oriMoveDist = __dist;
                }
            }
        }

        private void DesignerCanvas_TouchUp(object sender, System.Windows.Input.TouchEventArgs e) {
            if (DesignerCanvas != null && e.TouchDevice.Captured == DesignerCanvas)
                DesignerCanvas.ReleaseTouchCapture(e.TouchDevice);
        }

        private static void OnDesignerCanvasChanged(DependencyObject d, DependencyPropertyChangedEventArgs e) {
            if (d == null)
                return;

            ZoomBox target = (ZoomBox)d;
            DesignerCanvas oldDesignerCanvas = (DesignerCanvas)e.OldValue;
            DesignerCanvas newDesignerCanvas = target.DesignerCanvas;
            target.OnDesignerCanvasChanged(oldDesignerCanvas, newDesignerCanvas);
        }

        protected virtual void OnDesignerCanvasChanged(DesignerCanvas pOldDesignerCanvas, DesignerCanvas pNewDesignerCanvas) {
            firstId = -1;
            __pt2 = new Point();

            if (pOldDesignerCanvas != null) {
                pOldDesignerCanvas.LayoutUpdated -= new EventHandler(DesignerCanvas_LayoutUpdated);
                pOldDesignerCanvas.MouseWheel -= new MouseWheelEventHandler(DesignerCanvas_MouseWheel);

                pOldDesignerCanvas.PreviewTouchDown -= DesignerCanvas_TouchDown;
                pOldDesignerCanvas.PreviewTouchMove -= DesignerCanvas_TouchMove;
                pOldDesignerCanvas.PreviewTouchUp -= DesignerCanvas_TouchUp;
            }

            if (pNewDesignerCanvas != null) {
                pNewDesignerCanvas.LayoutUpdated += new EventHandler(DesignerCanvas_LayoutUpdated);
                pNewDesignerCanvas.MouseWheel += new MouseWheelEventHandler(DesignerCanvas_MouseWheel);
                pNewDesignerCanvas.LayoutTransform = ScaleTransform;

                // pNewDesignerCanvas.IsManipulationEnabled = true;

                pNewDesignerCanvas.PreviewTouchDown += DesignerCanvas_TouchDown;
                pNewDesignerCanvas.PreviewTouchMove += DesignerCanvas_TouchMove;
                pNewDesignerCanvas.PreviewTouchUp += DesignerCanvas_TouchUp;
            }
        }

        public override void OnApplyTemplate() {
            base.OnApplyTemplate();

            if (ScrollViewer == null)
                return;

            __zoomThumb = Template.FindName("PART_ZoomThumb", this) as Thumb;
            if (__zoomThumb == null)
                throw new Exception("PART_ZoomThumb template is missing!");

            __zoomCanvas = Template.FindName("PART_ZoomCanvas", this) as Canvas;
            if (__zoomCanvas == null)
                throw new Exception("PART_ZoomCanvas template is missing!");

            __zoomSlider = Template.FindName("PART_ZoomSlider", this) as Slider;
            if (__zoomSlider == null)
                throw new Exception("PART_ZoomSlider template is missing!");

            __zoomThumb.DragDelta += new DragDeltaEventHandler(Thumb_DragDelta);
            __zoomSlider.ValueChanged += new RoutedPropertyChangedEventHandler<double>(ZoomSlider_ValueChanged);
            ScaleTransform = new ScaleTransform();
        }

        private void ZoomSlider_ValueChanged(object sender, RoutedPropertyChangedEventArgs<double> e) {
            double scale = e.NewValue / e.OldValue;
            double halfViewportHeight = ScrollViewer.ViewportHeight / 2;
            double newVerticalOffset = ((ScrollViewer.VerticalOffset + halfViewportHeight) * scale - halfViewportHeight);
            double halfViewportWidth = ScrollViewer.ViewportWidth / 2;
            double newHorizontalOffset = ((ScrollViewer.HorizontalOffset + halfViewportWidth) * scale - halfViewportWidth);
            ScaleTransform.ScaleX *= scale;
            ScaleTransform.ScaleY *= scale;
            ScrollViewer.ScrollToHorizontalOffset(newHorizontalOffset);
            ScrollViewer.ScrollToVerticalOffset(newVerticalOffset);
        }

        private void Thumb_DragDelta(object sender, DragDeltaEventArgs e) {
            double scale, xOffset, yOffset;
            InvalidateScale(out scale, out xOffset, out yOffset);
            ScrollViewer.ScrollToHorizontalOffset(ScrollViewer.HorizontalOffset + e.HorizontalChange / scale);
            ScrollViewer.ScrollToVerticalOffset(ScrollViewer.VerticalOffset + e.VerticalChange / scale);
        }

        private void DesignerCanvas_LayoutUpdated(object sender, EventArgs e) {
            if (__zoomThumb == null || ScrollViewer == null)
                return;

            double scale, xOffset, yOffset;
            InvalidateScale(out scale, out xOffset, out yOffset);
            __zoomThumb.Width = ScrollViewer.ViewportWidth * scale;
            __zoomThumb.Height = ScrollViewer.ViewportHeight * scale;
            Canvas.SetLeft(__zoomThumb, xOffset + ScrollViewer.HorizontalOffset * scale);
            Canvas.SetTop(__zoomThumb, yOffset + ScrollViewer.VerticalOffset * scale);
        }

        private void DesignerCanvas_MouseWheel(object sender, EventArgs e) {
            MouseWheelEventArgs wheel = (MouseWheelEventArgs)e;

            //divide the value by 10 so that it is more smooth
            double value = 0;

            if (wheel.Delta > 0)
                value = wheel.Delta > 10 ? 10 : wheel.Delta;
            else
                value = wheel.Delta < -10 ? -10 : wheel.Delta;

            __zoomSlider.Value += value;
        }

        private void InvalidateScale(out double scale, out double xOffset, out double yOffset) {
            if (DesignerCanvas == null || __zoomCanvas == null) {
                scale = 0;
                xOffset = 0;
                yOffset = 0;

                return;
            }

            double w = DesignerCanvas.ActualWidth * ScaleTransform.ScaleX;
            double h = DesignerCanvas.ActualHeight * ScaleTransform.ScaleY;

            // zoom canvas size
            double x = __zoomCanvas.ActualWidth;
            double y = __zoomCanvas.ActualHeight;
            double scaleX = x / w;
            double scaleY = y / h;
            scale = (scaleX < scaleY) ? scaleX : scaleY;
            xOffset = (x - scale * w) / 2;
            yOffset = (y - scale * h) / 2;
        }
    }
}