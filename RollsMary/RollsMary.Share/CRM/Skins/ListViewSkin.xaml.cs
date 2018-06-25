using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Share.CRM.Skins {
    public static class ListViewSkin {
        public static string GetGroupName(DependencyObject obj) => (string)obj.GetValue(GroupNameProperty);
        public static void SetGroupName(DependencyObject obj, string value) => obj.SetValue(GroupNameProperty, value);
        public static readonly DependencyProperty GroupNameProperty = DependencyProperty.RegisterAttached("GroupName", typeof(string), typeof(ListViewSkin));
    }

    public static class ListViewItem {
        public static bool GetIsReadOnly(DependencyObject obj) => (bool)obj.GetValue(IsReadOnlyProperty);
        public static void SetIsReadOnly(DependencyObject obj, bool value) => obj.SetValue(IsReadOnlyProperty, value);
        public static readonly DependencyProperty IsReadOnlyProperty = DependencyProperty.RegisterAttached("IsReadOnly", typeof(bool), typeof(ListViewItem), new FrameworkPropertyMetadata(false));

        #region ListViewItem Content Margin(system default value [6,0])
        public static Thickness GetContentMargin(DependencyObject obj) => (Thickness)obj.GetValue(ContentMarginProperty);
        public static void SetContentMargin(DependencyObject obj, Thickness value) => obj.SetValue(ContentMarginProperty, value);
        public static readonly DependencyProperty ContentMarginProperty = DependencyProperty.RegisterAttached("ContentMargin", typeof(Thickness), typeof(ListViewItem), new FrameworkPropertyMetadata(new Thickness(6, 0, 6, 0), (sender, e) => {
            var fe = sender as FrameworkElement;
            if (fe != null) {
                if (fe.IsLoaded)
                    SetMargin(fe, (Thickness)e.NewValue);
                else
                    fe.Loaded += (sender0, e0) => SetMargin(fe, (Thickness)e.NewValue);
            }
        }));

        private static void SetMargin(FrameworkElement fe, Thickness margin) {
            if (fe != null) {
                if (fe is GridViewRowPresenter) {
                    foreach (var item in LogicalTreeHelper.GetChildren(fe)) {
                        var cell = item as FrameworkElement;
                        if (cell != null)
                            cell.Margin = margin;
                    }
                } else {
                    fe.Margin = margin;
                }
            }
        }
        #endregion

        public static Style GetRowDetailStyle(DependencyObject obj) => (Style)obj.GetValue(RowDetailStyleProperty);
        public static void SetRowDetailStyle(DependencyObject obj, Style value) => obj.SetValue(RowDetailStyleProperty, value);
        public static readonly DependencyProperty RowDetailStyleProperty = DependencyProperty.RegisterAttached("RowDetailStyle", typeof(Style), typeof(ListViewItem));

        public static bool GetIsRowDetailVisible(DependencyObject obj) => (bool)obj.GetValue(IsRowDetailVisibleProperty);
        public static void SetIsRowDetailVisible(DependencyObject obj, bool value) => obj.SetValue(IsRowDetailVisibleProperty, value);
        public static readonly DependencyProperty IsRowDetailVisibleProperty = DependencyProperty.RegisterAttached("IsRowDetailVisible", typeof(bool), typeof(ListViewItem), new FrameworkPropertyMetadata(false));

        #region DropDownButton
        public static double GetDropDownButtonWidth(DependencyObject obj) => (double)obj.GetValue(DropDownButtonWidthProperty);
        public static void SetDropDownButtonWidth(DependencyObject obj, double value) => obj.SetValue(DropDownButtonWidthProperty, value);
        public static readonly DependencyProperty DropDownButtonWidthProperty = DependencyProperty.RegisterAttached("DropDownButtonWidth", typeof(double), typeof(ListViewItem));

        public static Visibility GetDropDownButtonVisibility(DependencyObject obj) => (Visibility)obj.GetValue(DropDownButtonVisibilityProperty);
        public static void SetDropDownButtonVisibility(DependencyObject obj, Visibility value) => obj.SetValue(DropDownButtonVisibilityProperty, value);
        public static readonly DependencyProperty DropDownButtonVisibilityProperty = DependencyProperty.RegisterAttached("DropDownButtonVisibility", typeof(Visibility), typeof(ListViewItem), new FrameworkPropertyMetadata(Visibility.Visible));
        #endregion
    }

    public static class GridViewHeader {
        public static bool GetCanResizeColumn(DependencyObject obj) => (bool)obj.GetValue(CanResizeColumnProperty);
        public static void SetCanResizeColumn(DependencyObject obj, bool value) => obj.SetValue(CanResizeColumnProperty, value);
        public static readonly DependencyProperty CanResizeColumnProperty = DependencyProperty.RegisterAttached("CanResizeColumn", typeof(bool), typeof(GridViewHeader), new FrameworkPropertyMetadata(true));
    }
}
