using RollsMary.Base.Model;
using RollsMary.Share.Global;
using System;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Controls.Primitives;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.Base.SystemClass {

    /// <summary>
    /// Used to translate mouse events into touch events, enabling a unified
    /// input processing pipeline.
    /// </summary>
    /// <remarks>This class originally comes from Blake.NUI - http://blakenui.codeplex.com</remarks>
    public class MouseTouchDevice : TouchDevice {

        #region Class Members

        private static MouseTouchDevice device;

        public Point Position { get; set; }

        #endregion Class Members

        #region Public Static Methods

        public static void RegisterEvents(FrameworkElement root) {
            root.PreviewMouseDown += MouseDown;
            root.PreviewMouseMove += MouseMove;
            root.PreviewMouseUp += MouseUp;
            root.LostMouseCapture += LostMouseCapture;
            root.MouseLeave += MouseLeave;
        }

        #endregion Public Static Methods

        #region Private Static Methods

        private static void MouseDown(object sender, MouseButtonEventArgs e) {
            if (device != null &&
                device.IsActive) {
                device.ReportUp();
                device.Deactivate();
                device = null;
            }
            device = new MouseTouchDevice(e.MouseDevice.GetHashCode());
            device.SetActiveSource(e.MouseDevice.ActiveSource);
            device.Position = e.GetPosition(null);
            device.Activate();
            device.ReportDown();
        }

        private static void MouseMove(object sender, MouseEventArgs e) {
            if (device != null &&
                device.IsActive) {
                device.Position = e.GetPosition(null);
                device.ReportMove();
            }
        }

        private static void MouseUp(object sender, MouseButtonEventArgs e) {
            LostMouseCapture(sender, e);
        }

        private static void LostMouseCapture(object sender, MouseEventArgs e) {
            if (device != null &&
                device.IsActive) {
                device.Position = e.GetPosition(null);
                device.ReportUp();
                device.Deactivate();
                device = null;
            }
        }

        private static void MouseLeave(object sender, MouseEventArgs e) {
            LostMouseCapture(sender, e);
        }

        #endregion Private Static Methods

        #region Constructors

        public MouseTouchDevice(int deviceId) :
            base(deviceId) {
            Position = new Point();
        }

        #endregion Constructors

        #region Overridden methods

        public override TouchPointCollection GetIntermediateTouchPoints(IInputElement relativeTo) {
            return new TouchPointCollection();
        }

        public override TouchPoint GetTouchPoint(IInputElement relativeTo) {
            Point point = Position;
            if (relativeTo != null) {
                point = this.ActiveSource.RootVisual.TransformToDescendant((Visual)relativeTo).Transform(Position);
            }

            Rect rect = new Rect(point, new Size(1, 1));

            return new TouchPoint(this, point, rect, TouchAction.Move);
        }

        #endregion Overridden methods
    }

    public class DragThumb : Thumb {
        private Canvas __canvas;

        //private double initialAngle;
        private RotateTransform __rotateTransform;

        private Vector __startVector;
        private Point __startMargin;
        private Point __centerPoint;
        private ContentPresenter __presenterItem;

        private bool __isRotating = false;

        public static readonly DependencyProperty AllowRotateProperty =
          DependencyProperty.Register("AllowRotate", typeof(bool), typeof(DragThumb), new FrameworkPropertyMetadata(false, FrameworkPropertyMetadataOptions.AffectsRender, OnAllowRotateChange));

        public static readonly DependencyProperty IsDragIntoProperty =
          DependencyProperty.Register("IsDragInto", typeof(bool), typeof(DragThumb), new FrameworkPropertyMetadata(false, FrameworkPropertyMetadataOptions.AffectsRender, OnIsDragIntoChange));

        private static void OnAllowRotateChange(DependencyObject sender, DependencyPropertyChangedEventArgs e) {
            var item = sender as DragThumb;

            if (item == null)
                return;

            if ((bool)e.NewValue)
                item.Opacity = 0;
        }

        private static void OnIsDragIntoChange(DependencyObject sender, DependencyPropertyChangedEventArgs e) {
        }

        public bool AllowRotate {
            get { return (bool)GetValue(AllowRotateProperty); }
            set { SetValue(AllowRotateProperty, value); }
        }

        public bool IsDragInto {
            get { return (bool)GetValue(IsDragIntoProperty); }
            set { SetValue(IsDragIntoProperty, value); }
        }

        public bool IsRotating {
            get { return __isRotating; }
            set { __isRotating = value; }
        }

        public DragThumb() {
            base.DragStarted += new DragStartedEventHandler(this.DragThumb_DragStarted);
            base.DragDelta += new DragDeltaEventHandler(DragThumb_DragDelta);
        }

        private void DragThumb_DragDelta(object sender, DragDeltaEventArgs e) {
            if (IsDragInto || !AllowDrop)
                return;

            DragDropModelBase _item = this.DataContext as DragDropModelBase;

            if (_item == null)
                return;

            //目前通過 AllowRote 來控制座位是否會根據 drag 調整位置
            if (!AllowRotate)
                _item.wIsNeedChangeSeatLoc = false;

            //if (designerItem != null && designerItem.IsSelected) {
            double _minLeft = double.MaxValue;
            double _minTop = double.MaxValue;

            // we only move DesignerItems
            // var designerItems = designerItem.SelectedItems;

            // foreach (DesignerItemViewModelBase item in designerItems.OfType<DragDropModelBase>()) {
            double _left = _item.wLeft;
            double _top = _item.wTop;

            //_minLeft = double.IsNaN(_left) ? 0 : Math.Min(_left, _minLeft);
            //_minTop = double.IsNaN(_top) ? 0 : Math.Min(_top, _minTop);

            double _deltaHorizontal = e.HorizontalChange;//Math.Max(-_minLeft, e.HorizontalChange);
            double _deltaVertical = e.VerticalChange;//Math.Max(-_minTop, e.VerticalChange);

            //System.Diagnostics.Debug.WriteLine("DeltaVector<<<< left: " + _deltaHorizontal.ToString() + ", top: " + _deltaVertical.ToString());

            if (this.__canvas != null) {
                Point _currentPoint = Mouse.GetPosition(this.__canvas);
                Vector _deltaVector = Point.Subtract(_currentPoint, this.__centerPoint);

                //System.Diagnostics.Debug.WriteLine("DeltaVector<<<<X: " + _currentPoint.X.ToString() + ", Y: " + _currentPoint.Y.ToString());

                double _angle = Vector.AngleBetween(this.__startVector, _deltaVector);

                int _deltaAngle = (int)Math.Round(_angle, 0);

                //System.Diagnostics.Debug.WriteLine("Angle#### " + _deltaAngle.ToString());
                
                if (AllowRotate && _item.IsRotating) {
                    _item.wDeltaRotation = _deltaAngle;
                }
                else {
                    if (_item.wIsNeedChangeSeatLoc) {
                        _item.wLeft += Convert.ToInt32(_deltaHorizontal);
                        _item.wTop += Convert.ToInt32(_deltaVertical);
                    }
                    else {
                        _item.wSeatTextLeft = (_currentPoint.X - __startMargin.X);
                        _item.wSeatTextTop = (_currentPoint.Y - __startMargin.Y);
                        //通過控制wIsTextLocChanged來change wTextLeft和wTextTop
                        _item.wIsTextLocChanged = !_item.wIsTextLocChanged;
                    }
                }

                //RotateTransform rotateTransform = this.canvas.RenderTransform as RotateTransform;
                //rotateTransform.Angle = this.initialAngle + Math.Round(angle, 0);
                //this.canvas.InvalidateMeasure();
            }
            else {
                _item.wLeft += Convert.ToInt32(_deltaHorizontal);
                _item.wTop += Convert.ToInt32(_deltaVertical);
            }
            
            e.Handled = true;
        }

        private void DragThumb_DragStarted(object sender, DragStartedEventArgs e) {
            this.__presenterItem = Func.FindParentContentPresenter(this) as ContentPresenter;

            if (this.__presenterItem != null) {
                this.__canvas = Func.FindParentCanvas(this) as Canvas;

                if (this.__canvas != null) {
                    this.__centerPoint = this.TranslatePoint(
                        new Point(this.__presenterItem.ActualWidth,
                                  this.__presenterItem.ActualHeight),
                                  this.__canvas);

                    DragDropModelBase _item = this.DataContext as DragDropModelBase;
                    if (_item == null)
                        return;

                    Point _startPoint = Mouse.GetPosition(this.__canvas);
                    //這裡用wOutSeatTestLeft和wOutSeatTextTop,因為在可顯示範圍外的要賦值給可現實邊緣的值
                    __startMargin.X = _startPoint.X - _item.wOutSeatTextLeft;
                    __startMargin.Y = _startPoint.Y - _item.wOutSeatTextTop;

                    this.__startVector = Point.Subtract(_startPoint, this.__centerPoint);
                    
                    //System.Diagnostics.Debug.WriteLine("StartVector>>>>X: " + _startPoint.X.ToString() + ", Y: " + _startPoint.Y.ToString());

                    this.__rotateTransform = this.__canvas.RenderTransform as RotateTransform;
                    //if (this.rotateTransform == null) {
                    //    this.canvas.RenderTransform = new RotateTransform(0);
                    //    this.initialAngle = 0;
                    //}
                    //else {
                    //    this.initialAngle = this.rotateTransform.Angle;
                    //}
                }
            }
        }

        protected override void OnMouseEnter(MouseEventArgs e) {
            if (!SysInfo.IsTouchDevice)
                OnPreviewTouchMouseEnter(e);
        }

        protected override void OnMouseLeave(MouseEventArgs e) {
            if (!SysInfo.IsTouchDevice)
                OnPreviewTouchMouseLeave(e);
        }

        protected override void OnPreviewTouchDown(TouchEventArgs e) {
            DragDropModelBase _item = this.DataContext as DragDropModelBase;

            if (_item != null) {
                _item.wShowDetails = !_item.wShowDetails;
            }
        }

        protected override void OnPreviewTouchUp(TouchEventArgs e) {
            // OnPreviewTouchMouseEnter(e);
        }

        private void OnPreviewTouchMouseEnter(EventArgs e) {
            DragDropModelBase _item = this.DataContext as DragDropModelBase;

            if (_item != null) {
                _item.wShowDetails = true;
            }
        }

        private void OnPreviewTouchMouseLeave(EventArgs e) {
            DragDropModelBase _item = this.DataContext as DragDropModelBase;
            if (_item != null) {
                _item.wShowDetails = false;
            }
        }

        protected override void OnMouseDoubleClick(MouseButtonEventArgs e) {
            if (!AllowRotate)
                return;

            DragDropModelBase _item = this.DataContext as DragDropModelBase;

            if (_item != null) {
                _item.IsRotating = !_item.IsRotating;
                this.Opacity = _item.IsRotating ? 0.5 : 0;
            }

            base.OnMouseDoubleClick(e);
        }

        //private void RotateThumb_DragDelta(object sender, DragDeltaEventArgs e) {
        //    if (this.designerItem != null && this.canvas != null) {
        //        Point currentPoint = Mouse.GetPosition(this.canvas);
        //        Vector deltaVector = Point.Subtract(currentPoint, this.centerPoint);

        //        double angle = Vector.AngleBetween(this.startVector, deltaVector);

        //        RotateTransform rotateTransform = this.canvas.RenderTransform as RotateTransform;
        //        rotateTransform.Angle = this.initialAngle + Math.Round(angle, 0);
        //        this.canvas.InvalidateMeasure();
        //    }
        //}
    }
}