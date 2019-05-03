using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.Base.SystemClass {
    public class ListViewEx : ListView {
        public object PagerObj = null;
        protected override void OnPreviewMouseWheel(MouseWheelEventArgs e) {
            Decorator _border = VisualTreeHelper.GetChild(this, 0) as Decorator;
            ScrollViewer _scrollViewer = _border.Child as ScrollViewer;

            bool _raiseToParent = false;
            if (e.Delta >= 0) {
                if (_scrollViewer.VerticalOffset == 0) {
                    _raiseToParent = true;
                }
            } else {
                if (_scrollViewer.VerticalOffset == _scrollViewer.ScrollableHeight) {
                    _raiseToParent = true;
                }
            }

            if (_raiseToParent) {
                e.Handled = true;

                var _e2 = new MouseWheelEventArgs(e.MouseDevice, e.Timestamp, e.Delta);
                _e2.RoutedEvent = UIElement.MouseWheelEvent;
                this.RaiseEvent(_e2);
            }
        }

        protected override void OnItemsSourceChanged(IEnumerable oldValue, IEnumerable newValue) {
            base.OnItemsSourceChanged(oldValue, newValue);
            var gv = (GridView)this.View;
            if (gv != null) {
                foreach (GridViewColumn c in gv.Columns.Where(column => Double.IsNaN(column.Width))) {
                    c.Width = c.ActualWidth;
                    c.Width = double.NaN;
                }
            }
        }
    }
}
