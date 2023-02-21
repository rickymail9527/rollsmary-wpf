using System;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.Base.SystemClass {

    public class DesignerCanvas : Canvas {

        private Point? rubberbandSelectionStartPoint = null;

        public DesignerCanvas() {
            this.AllowDrop = true;
        }

        protected override void OnMouseDown(MouseButtonEventArgs e) {
            base.OnMouseDown(e);

            if (e.LeftButton == MouseButtonState.Pressed) {
                //if we are source of event, we are rubberband selecting
                if (e.Source == this) {
                    // in case that this click is the start for a
                    // drag operation we cache the start point
                    rubberbandSelectionStartPoint = e.GetPosition(this);

                    e.Handled = true;
                }
            }
        }

        protected override void OnMouseUp(MouseButtonEventArgs e) {
            base.OnMouseUp(e);
        }

        protected override void OnMouseMove(MouseEventArgs e) {
            base.OnMouseMove(e);

            // if mouse button is not pressed we have no drag operation, ...
            if (e.LeftButton != MouseButtonState.Pressed)
                rubberbandSelectionStartPoint = null;

            // ... but if mouse button is pressed and start
            // point value is set we do have one
            if (this.rubberbandSelectionStartPoint.HasValue) {
                // create rubberband adorner
                AdornerLayer adornerLayer = AdornerLayer.GetAdornerLayer(this);
                if (adornerLayer != null) {
                    RubberbandAdorner adorner = new RubberbandAdorner(this, rubberbandSelectionStartPoint);
                    if (adorner != null) {
                        adornerLayer.Add(adorner);
                    }
                }
            }

            e.Handled = true;
        }

        protected override Size MeasureOverride(Size constraint) {
            Size size = new Size();

            foreach (UIElement element in this.InternalChildren) {
                double left = Canvas.GetLeft(element);
                double top = Canvas.GetTop(element);
                left = double.IsNaN(left) ? 0 : left;
                top = double.IsNaN(top) ? 0 : top;

                //measure desired size for each child
                element.Measure(constraint);

                Size desiredSize = element.DesiredSize;
                if (!double.IsNaN(desiredSize.Width) && !double.IsNaN(desiredSize.Height)) {
                    size.Width = Math.Max(size.Width, left + desiredSize.Width);
                    size.Height = Math.Max(size.Height, top + desiredSize.Height);
                }
            }
            // add margin
            size.Width += 10;
            size.Height += 10;
            return size;
        }

        private void HitTesting(Point hitPoint) {
            DependencyObject hitObject = this.InputHitTest(hitPoint) as DependencyObject;
            while (hitObject != null &&
                    hitObject.GetType() != typeof(DesignerCanvas)) {

                hitObject = VisualTreeHelper.GetParent(hitObject);
            }
        }

        protected override void OnDrop(DragEventArgs e) {
            base.OnDrop(e);
            //DragObject dragObject = e.Data.GetData(typeof(DragObject)) as DragObject;
            //if (dragObject != null) {
            //    (DataContext as IDiagramViewModel).ClearSelectedItemsCommand.Execute(null);
            //    Point position = e.GetPosition(this);
            //    DesignerItemViewModelBase itemBase = (DesignerItemViewModelBase)Activator.CreateInstance(dragObject.ContentType);
            //    itemBase.Left = Math.Max(0, position.X - DesignerItemViewModelBase.ItemWidth / 2);
            //    itemBase.Top = Math.Max(0, position.Y - DesignerItemViewModelBase.ItemHeight / 2);
            //    itemBase.IsSelected = true;
            //    (DataContext as IDiagramViewModel).AddItemCommand.Execute(itemBase);
            //}
            e.Handled = true;
        }
    }
}