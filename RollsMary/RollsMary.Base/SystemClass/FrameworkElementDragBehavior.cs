using RollsMary.Base.Model;
using System.Threading;
using System.Windows;
using System.Windows.Input;
using System.Windows.Interactivity;
using System.Windows.Media;
using System.Windows.Threading;

namespace RollsMary.Base.SystemClass {

    public class FrameworkElementDragBehavior : Behavior<FrameworkElement> {
        private bool isMouseClicked = false;

        protected override void OnAttached() {
            base.OnAttached();
            this.AssociatedObject.MouseLeftButtonDown += new MouseButtonEventHandler(AssociatedObject_MouseLeftButtonDown);
            this.AssociatedObject.MouseLeftButtonUp += new MouseButtonEventHandler(AssociatedObject_MouseLeftButtonUp);
            this.AssociatedObject.MouseLeave += new MouseEventHandler(AssociatedObject_MouseLeave);
            this.AssociatedObject.PreviewTouchDown += AssociatedObject_PreviewTouchDown;
        }

        private void AssociatedObject_PreviewTouchDown(object sender, TouchEventArgs e) {
            IDragable dragObject = this.AssociatedObject.DataContext as IDragable;
            if (dragObject != null) {
                //Trigger environment drag event
                DependencyObject _oriObj = VisualTreeHelper.GetParent(AssociatedObject);
                int _tryTimes = 30;
                while (_oriObj != null && _tryTimes > 0) {
                    if (_oriObj as FrameworkElement != null) {
                        FrameworkElement _oriFe = _oriObj as FrameworkElement;
                        if (_oriFe.DataContext.GetType() == dragObject.EnviornmentDataType) {
                            IDragableContainer source = _oriFe.DataContext as IDragableContainer;
                            source.DragChild(AssociatedObject);
                            break;
                        }
                    }
                    _oriObj = VisualTreeHelper.GetParent(_oriObj);
                    _tryTimes--;
                }
            }
        }

        private void AssociatedObject_MouseLeftButtonDown(object sender, MouseButtonEventArgs e) {
            isMouseClicked = true;
        }

        private void AssociatedObject_MouseLeftButtonUp(object sender, MouseButtonEventArgs e) {
            isMouseClicked = false;
        }

        private void AssociatedObject_MouseLeave(object sender, MouseEventArgs e) {
            if (isMouseClicked) {
                //set the item's DataContext as the data to be transferred
                IDragable dragObject = this.AssociatedObject.DataContext as IDragable;
                if (dragObject != null) {
                    //DataObject data = new DataObject();
                    //data.SetData(dragObject.DataType, this.AssociatedObject.DataContext);
                    //System.Windows.DragDrop.DoDragDrop(this.AssociatedObject, data, DragDropEffects.Move);
                    Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal, (ThreadStart)delegate () {
                        DragDrop.DoDragDrop(AssociatedObject, AssociatedObject, DragDropEffects.Move);
                    });

                    IDragable target = this.AssociatedObject.DataContext as IDragable;

                    if (target != null)
                        target.Drag(this.AssociatedObject);
                }
            }
            isMouseClicked = false;
        }
    }
}