using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Text.RegularExpressions;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Base.SystemClass {
    public class GridViewColumnVisibilityManager {
        static Dictionary<GridViewColumn, double> originalColumnWidths = new Dictionary<GridViewColumn, double>();

        public static bool GetIsVisible(DependencyObject obj) {
            return (bool)obj.GetValue(IsVisibleProperty);
        }

        public static void SetIsVisible(DependencyObject obj, bool value) {
            obj.SetValue(IsVisibleProperty, value);
        }

        public static readonly DependencyProperty IsVisibleProperty =
            DependencyProperty.RegisterAttached("IsVisible", typeof(bool), typeof(GridViewColumnVisibilityManager), new UIPropertyMetadata(true, OnIsVisibleChanged));

        private static void OnIsVisibleChanged(DependencyObject d, DependencyPropertyChangedEventArgs e) {
            GridViewColumn gc = d as GridViewColumn;
            if (gc == null)
                return;

            if (GetIsVisible(gc) == false) {
                originalColumnWidths[gc] = gc.Width;
                gc.Width = 0;
            } else {
                if (gc.Width == 0)
                    gc.Width = originalColumnWidths[gc];
            }
        }

        #region Custom Query Column Visibility
        public static Option GetIsCustomQueryColumnVisible(DependencyObject obj) {
            return (Option)obj.GetValue(IsCustomQueryColumnVisibleProperty);
        }

        public static void SetIsCustomQueryColumnVisible(DependencyObject obj, Option value) {
            obj.SetValue(IsCustomQueryColumnVisibleProperty, value);
        }

        public static readonly DependencyProperty IsCustomQueryColumnVisibleProperty =
            DependencyProperty.RegisterAttached(
                "IsCustomQueryColumnVisible",
                typeof(Option),
                typeof(GridViewColumnVisibilityManager),
                new UIPropertyMetadata(OnIsCustomQueryColumnVisibleChanged));

        private static void OnIsCustomQueryColumnVisibleChanged(DependencyObject d, DependencyPropertyChangedEventArgs e) {
            ListView _listView = d as ListView;
            Option _viewColumn = e.NewValue as Option;
            string _viewColHeader;
            bool _isVisible;

            if (_listView == null || _viewColumn == null)
                return;

            _isVisible = GetIsCustomQueryColumnVisible(_listView).IsSelected;
            foreach (GridViewColumn _c in ((GridView)_listView.View).Columns) {
                if (_c.Header is string) {
                    _viewColHeader = Regex.Replace(((string)_c.Header), "▲|▼", "");

                    if (_viewColumn.Title == _viewColHeader) {
                        if (_isVisible && (_c.Width == 0 || double.IsNaN(_c.Width)))
                            _c.Width = double.NaN;
                        else if (!_isVisible)
                            _c.Width = 0;
                    }
                }
            }
        }
        #endregion
    }
}
