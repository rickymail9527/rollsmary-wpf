using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Text.RegularExpressions;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;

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

                    if (!Ex_GridViewColumn.GetIsLoaded(_c)) {
                        Ex_GridViewColumn.SetCellTemplate(_c, _c.CellTemplate);
                        Ex_GridViewColumn.SetDisplayMemberBinding(_c, _c.DisplayMemberBinding);
                        Ex_GridViewColumn.SetIsLoaded(_c, true);
                    }

                    if (_viewColumn.Title == _viewColHeader) {
                        if (_isVisible && (_c.Width == 0 || double.IsNaN(_c.Width))) {
                            _c.Width = double.NaN;
                            _c.CellTemplate = Ex_GridViewColumn.GetCellTemplate(_c);
                            _c.DisplayMemberBinding = Ex_GridViewColumn.GetDisplayMemberBinding(_c);
                        } else if (!_isVisible) {
                            _c.Width = 0;
                            _c.CellTemplate = null;
                            _c.DisplayMemberBinding = new Binding("_");
                        }
                    }
                }
            }
        }
        #endregion
    }

    static class Ex_GridViewColumn {
        public static void SetIsLoaded(DependencyObject obj, bool value) => obj.SetValue(IsLoadedProeprty, value);
        public static bool GetIsLoaded(DependencyObject obj) => (bool)obj.GetValue(IsLoadedProeprty);
        public static readonly DependencyProperty IsLoadedProeprty = DependencyProperty.RegisterAttached("IsLoaded", typeof(bool), typeof(Ex_GridViewColumn));

        public static void SetCellTemplate(DependencyObject obj, DataTemplate value) => obj.SetValue(Ex_GridViewColumn.CellTemplateProperty, value);
        public static DataTemplate GetCellTemplate(DependencyObject obj) => (DataTemplate)obj.GetValue(Ex_GridViewColumn.CellTemplateProperty);
        public static readonly DependencyProperty CellTemplateProperty = DependencyProperty.RegisterAttached("CellTemplate", typeof(DataTemplate), typeof(Ex_GridViewColumn));

        public static void SetDisplayMemberBinding(DependencyObject obj, BindingBase value) => obj.SetValue(Ex_GridViewColumn.DisplayMemberBindingProperty, value);
        public static BindingBase GetDisplayMemberBinding(DependencyObject obj) => (BindingBase)obj.GetValue(Ex_GridViewColumn.DisplayMemberBindingProperty);
        public static readonly DependencyProperty DisplayMemberBindingProperty = DependencyProperty.RegisterAttached("DisplayMemberBinding", typeof(BindingBase), typeof(Ex_GridViewColumn));
    }
}
