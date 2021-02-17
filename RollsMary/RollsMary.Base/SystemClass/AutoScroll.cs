using System;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Base.SystemClass {

    public static class AutoScroll {

        //===============ScrollDown=========
        public static readonly DependencyProperty LastUpdateProperty =
          DependencyProperty.RegisterAttached("LastUpdate", typeof(DateTime), typeof(AutoScroll), new PropertyMetadata(DateTime.Now, LastUpdatePropertyChanged));

        public static DateTime GetLastUpdate(DependencyObject obj) {
            return (DateTime)obj.GetValue(LastUpdateProperty);
        }

        public static void SetLastUpdate(DependencyObject obj, DateTime value) {
            obj.SetValue(LastUpdateProperty, value);
        }

        private static void LastUpdatePropertyChanged(DependencyObject d, DependencyPropertyChangedEventArgs e) {
            var scrollViewer = d as ScrollViewer;

            scrollViewer.ScrollToBottom();
        }

        //===============ScrollUp=========
        public static bool GetScrollToTop(DependencyObject obj) {
            return (bool)obj.GetValue(ScrollToTopProperty);
        }

        public static void SetScrollToTop(DependencyObject obj, bool value) {
            obj.SetValue(ScrollToTopProperty, value);
        }

        public static readonly DependencyProperty ScrollToTopProperty =
            DependencyProperty.RegisterAttached("ScrollToTop", typeof(bool), typeof(AutoScroll), new PropertyMetadata(false, (o, e) => {
                var scrollViewer = o as ScrollViewer;
                if (scrollViewer == null) {
                    return;
                }
                scrollViewer.ScrollToTop();
            }));


        //===============ScrollToPosition=========
        public static int GetScrollToPosition(DependencyObject obj) {
            return (int)obj.GetValue(ScrollToPositionProperty);
        }

        public static void SetScrollToPosition(DependencyObject obj, int value) {
            obj.SetValue(ScrollToPositionProperty, value);
        }

        public static readonly DependencyProperty ScrollToPositionProperty =
            DependencyProperty.RegisterAttached("ScrollToPosition", typeof(int), typeof(AutoScroll), new PropertyMetadata(-1, ScrollToPositionPropertyChanged));


        private static void ScrollToPositionPropertyChanged(DependencyObject d, DependencyPropertyChangedEventArgs e) {
            var scrollViewer = d as ScrollViewer;
            int _position = (int)e.NewValue;
            double _extentHeight = scrollViewer.ExtentHeight;


            scrollViewer.ScrollToVerticalOffset((_extentHeight / 4) * _position);
        }
    }
}