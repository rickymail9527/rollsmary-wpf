using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.ComponentModel;
using System.Diagnostics.Contracts;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interactivity;
using System.Windows.Media;

namespace RollsMary.Base {

    public class ScrollIntoViewForListBox : Behavior<ListBox> {

        /// <summary>
        ///  When Beahvior is attached
        /// </summary>
        protected override void OnAttached() {
            base.OnAttached();
            this.AssociatedObject.SelectionChanged += AssociatedObject_SelectionChanged;
        }

        /// <summary>
        /// On Selection Changed
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void AssociatedObject_SelectionChanged(object sender,
                                               SelectionChangedEventArgs e) {
            if (sender is ListBox) {
                ListBox listBox = (sender as ListBox);
                if (listBox.SelectedItem != null) {
                    listBox.Dispatcher.BeginInvoke(
                        (Action)(() => {
                            listBox.UpdateLayout();
                            if (listBox.SelectedItem !=
                                null)
                                listBox.ScrollIntoView(
                                    listBox.SelectedItem);
                        }));
                }
            }
        }

        /// <summary>
        /// When behavior is detached
        /// </summary>
        protected override void OnDetaching() {
            base.OnDetaching();
            this.AssociatedObject.SelectionChanged -=
                AssociatedObject_SelectionChanged;
        }
    }

    public class ListViewBehavior : Behavior<ListView> {
        public static readonly DependencyProperty HideColumnsProperty = DependencyProperty.RegisterAttached("HideColumns", typeof(string), typeof(ListViewBehavior), new FrameworkPropertyMetadata(HideColumnsChangedCallback));

        public static string GetHideColumns(UIElement element) {
            return (string)element.GetValue(HideColumnsProperty);
        }

        public static void SetHideColumns(UIElement element, string value) {
            element.SetValue(HideColumnsProperty, value);
        }

        private static void HideColumnsChangedCallback(DependencyObject sender, DependencyPropertyChangedEventArgs args) {
            //create backup of the listview columns and save it into Tag property of ListView
            List<GridViewColumn> columnsCache = null;
            ListView lv = (ListView)sender;
            if (lv.View != null && args.NewValue != null) {
                GridView gv = ((GridView)lv.View);
                if (lv.Tag == null) {
                    columnsCache = new List<GridViewColumn>();
                    foreach (GridViewColumn col in gv.Columns) {
                        columnsCache.Add(col);
                    }
                    lv.Tag = columnsCache;
                } else {
                    columnsCache = ((List<GridViewColumn>)lv.Tag);
                }

                //clear all the columns and put ListView into their deafult columns.
                gv.Columns.Clear();
                foreach (GridViewColumn cl in columnsCache) {
                    gv.Columns.Add(cl);
                }

                //make a list of delete columns
                string newColumnsToHide = (string)args.NewValue;
                List<GridViewColumn> columntoDeleteList = new List<GridViewColumn>();
                foreach (string s in newColumnsToHide.Split(',')) {
                    int columnToHide;
                    if (int.TryParse(s, out columnToHide)) {
                        columntoDeleteList.Add(gv.Columns[columnToHide]);
                    }
                }

                //delete the columns
                columntoDeleteList.ForEach(w => gv.Columns.Remove(w));
            }
        }
    }

    public class GridViewColumnResizeBehaviour : Behavior<ListView> {

        /// <summary>
        /// Listens for when the <see cref="ItemsControl.Items"/> collection changes.
        /// </summary>
        protected override void OnAttached() {
            base.OnAttached();

            var listView = AssociatedObject;
            if (listView == null)
                return;

            AddHandler(listView.Items);
        }

        private void AddHandler(INotifyCollectionChanged sourceCollection) {
            Contract.Requires(sourceCollection != null);

            sourceCollection.CollectionChanged += OnListViewItemsCollectionChanged;
        }

        private void RemoveHandler(INotifyCollectionChanged sourceCollection) {
            Contract.Requires(sourceCollection != null);

            sourceCollection.CollectionChanged -= OnListViewItemsCollectionChanged;
        }

        private void OnListViewItemsCollectionChanged(object sender, NotifyCollectionChangedEventArgs notifyCollectionChangedEventArgs) {
            var listView = AssociatedObject;
            if (listView == null)
                return;

            var gridView = listView.View as GridView;
            if (gridView == null)
                return;

            // If the column is automatically sized, change the column width to re-apply automatic width
            foreach (var column in gridView.Columns.Where(column => Double.IsNaN(column.Width))) {
                Contract.Assume(column != null);
                column.Width = column.ActualWidth;
                column.Width = Double.NaN;
            }
        }

        /// <summary>
        /// Stops listening for when the <see cref="ItemsControl.Items"/> collection changes.
        /// </summary>
        protected override void OnDetaching() {
            var listView = AssociatedObject;
            if (listView != null)
                RemoveHandler(listView.Items);

            base.OnDetaching();
        }
    }

    public class ClickSelectAllBehavior : Behavior<TextBox> {

        protected override void OnAttached() {
            base.OnAttached();
            AssociatedObject.GotKeyboardFocus += AssociatedObjectGotKeyboardFocus;
            AssociatedObject.GotMouseCapture += AssociatedObjectGotMouseCapture;
            AssociatedObject.PreviewMouseLeftButtonDown += AssociatedObjectPreviewMouseLeftButtonDown;
        }

        protected override void OnDetaching() {
            base.OnDetaching();
            AssociatedObject.GotKeyboardFocus -= AssociatedObjectGotKeyboardFocus;
            AssociatedObject.GotMouseCapture -= AssociatedObjectGotMouseCapture;
            AssociatedObject.PreviewMouseLeftButtonDown -= AssociatedObjectPreviewMouseLeftButtonDown;
        }

        private void AssociatedObjectGotKeyboardFocus(object sender,
            System.Windows.Input.KeyboardFocusChangedEventArgs e) {
            AssociatedObject.SelectAll();
        }

        private void AssociatedObjectGotMouseCapture(object sender,
            System.Windows.Input.MouseEventArgs e) {
            AssociatedObject.SelectAll();
        }

        private void AssociatedObjectPreviewMouseLeftButtonDown(object sender, MouseButtonEventArgs e) {
            if (!AssociatedObject.IsKeyboardFocusWithin) {
                AssociatedObject.Focus();
                e.Handled = true;
            }
        }
    }

    public class PWClickSelectAllBehavior : Behavior<PasswordBox> {

        protected override void OnAttached() {
            base.OnAttached();
            AssociatedObject.GotKeyboardFocus += AssociatedObjectGotKeyboardFocus;
            AssociatedObject.GotMouseCapture += AssociatedObjectGotMouseCapture;
            AssociatedObject.PreviewMouseLeftButtonDown += AssociatedObjectPreviewMouseLeftButtonDown;
        }

        protected override void OnDetaching() {
            base.OnDetaching();
            AssociatedObject.GotKeyboardFocus -= AssociatedObjectGotKeyboardFocus;
            AssociatedObject.GotMouseCapture -= AssociatedObjectGotMouseCapture;
            AssociatedObject.PreviewMouseLeftButtonDown -= AssociatedObjectPreviewMouseLeftButtonDown;
        }

        private void AssociatedObjectGotKeyboardFocus(object sender,
            System.Windows.Input.KeyboardFocusChangedEventArgs e) {
            AssociatedObject.SelectAll();
        }

        private void AssociatedObjectGotMouseCapture(object sender,
            System.Windows.Input.MouseEventArgs e) {
            AssociatedObject.SelectAll();
        }

        private void AssociatedObjectPreviewMouseLeftButtonDown(object sender, MouseButtonEventArgs e) {
            if (!AssociatedObject.IsKeyboardFocusWithin) {
                AssociatedObject.Focus();
                e.Handled = true;
            }
        }
    }

    public sealed class IgnoreMouseWheelBehavior : Behavior<ListBox> {

        protected override void OnAttached() {
            base.OnAttached();
            AssociatedObject.PreviewMouseWheel += AssociatedObject_PreviewMouseWheel;
        }

        protected override void OnDetaching() {
            AssociatedObject.PreviewMouseWheel -= AssociatedObject_PreviewMouseWheel;
            base.OnDetaching();
        }

        private void AssociatedObject_PreviewMouseWheel(object sender, MouseWheelEventArgs e) {
            Decorator _border = VisualTreeHelper.GetChild(AssociatedObject, 0) as Decorator;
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
                AssociatedObject.RaiseEvent(_e2);
            }
        }
    }



   


    public sealed class AutoFitBehavior : Behavior<ListView> {

        protected override void OnAttached() {
            base.OnAttached();
            AssociatedObject.PreviewMouseWheel += AssociatedObject_PreviewMouseWheel;
            TypeDescriptor.GetProperties(AssociatedObject)["ItemsSource"].AddValueChanged(AssociatedObject, new EventHandler(AssociatedObject_ItemsSourceChanged));
        }

        protected override void OnDetaching() {
            AssociatedObject.PreviewMouseWheel -= AssociatedObject_PreviewMouseWheel;
            TypeDescriptor.GetProperties(AssociatedObject)["ItemsSource"].RemoveValueChanged(AssociatedObject, new EventHandler(AssociatedObject_ItemsSourceChanged));
            base.OnDetaching();
        }

        private void AssociatedObject_PreviewMouseWheel(object sender, MouseWheelEventArgs e) {
            if (e.Delta != 0) {
                GridView _gv = AssociatedObject.View as GridView;
                if (_gv != null) {
                    foreach (var c in _gv.Columns) {
                        // Code below was found in GridViewColumnHeader.OnGripperDoubleClicked() event handler (using Reflector)
                        // i.e. it is the same code that is executed when the gripper is double clicked
                        if (double.IsNaN(c.Width)) {
                            c.Width = c.ActualWidth;
                        }
                        c.Width = double.NaN;
                    }
                }
            }
        }

        private void AssociatedObject_ItemsSourceChanged(object sender, EventArgs e) {
            GridView _gv = AssociatedObject.View as GridView;
            if (_gv != null && AssociatedObject.ItemsSource != null) {
                foreach (var c in _gv.Columns) {
                    // Code below was found in GridViewColumnHeader.OnGripperDoubleClicked() event handler (using Reflector)
                    // i.e. it is the same code that is executed when the gripper is double clicked
                    if (double.IsNaN(c.Width)) {
                        c.Width = c.ActualWidth;
                    }
                    c.Width = double.NaN;
                }
            }
        }
    }
}