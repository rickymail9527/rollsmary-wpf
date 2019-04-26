using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.Share.CRM.Skins {
    public static class ListViewSkin {
        #region ListView分組，在同一個Group內，SelectedItem單選
        private static Dictionary<string, List<ListView>> Group = new Dictionary<string, List<ListView>>();

        public static string GetGroupName(DependencyObject obj) => (string)obj.GetValue(GroupNameProperty);
        public static void SetGroupName(DependencyObject obj, string value) => obj.SetValue(GroupNameProperty, value);
        public static readonly DependencyProperty GroupNameProperty = DependencyProperty.RegisterAttached("GroupName", typeof(string), typeof(ListViewSkin), new FrameworkPropertyMetadata((sender, e) => {
            var _listview = sender as ListView;
            if (_listview != null) {
                var _oldGroup = (string)e.OldValue ?? string.Empty;
                var _newGroup = (string)e.NewValue ?? string.Empty;
                // 從舊Group刪除
                if (Group.Keys.Contains(_oldGroup)) {
                    var _lst = Group[_oldGroup];
                    if (_lst.Contains(_listview)) {
                        _lst.Remove(_listview);
                        _listview.SelectionChanged -= OnSelectionChanged;
                    }
                }

                // 加入到新Group
                if (!Group.Keys.Contains(_newGroup)) {
                    Group.Add(_newGroup, new List<ListView>());
                }

                {
                    var _lst = Group[_newGroup];
                    if (!_lst.Contains(_listview)) {
                        _lst.Add(_listview);
                        _listview.SelectionChanged += OnSelectionChanged;
                    }
                }
            }
        }));

        private static void OnSelectionChanged(object sender, SelectionChangedEventArgs e) {
            var _listview = sender as ListView;
            if (_listview?.SelectedItem != null) {
                var _groupName = GetGroupName(_listview);
                if (Group.Keys.Contains(_groupName)) {
                    var _lst = Group[_groupName];
                    if (_lst.Contains(_listview)) {
                        _lst.Where(item => item != _listview).ToList().ForEach(item => item.SelectedIndex = -1);
                    }
                }
            }
        }
        #endregion

        #region ListView滾輪事件
        public static bool GetRaiseMouseWheelEvent(DependencyObject obj) => (bool)obj.GetValue(RaiseMouseWheelEventProperty);
        public static void SetRaiseMouseWheelEvent(DependencyObject obj, bool value) => obj.SetValue(RaiseMouseWheelEventProperty, value);
        public static readonly DependencyProperty RaiseMouseWheelEventProperty = DependencyProperty.RegisterAttached("RaiseMouseWheelEvent", typeof(bool), typeof(ListViewSkin), new FrameworkPropertyMetadata(false, (sender, e) => {
            var _lv = sender as ItemsControl;

            if (_lv != null) {
                if (_lv.IsLoaded) {
                    SetLVPreviewMouseWheelEvent(_lv, (bool)e.NewValue);
                } else {
                    _lv.Loaded += (ss, ee) => SetLVPreviewMouseWheelEvent(_lv, (bool)e.NewValue);
                }
            }
        }));

        private static void SetLVPreviewMouseWheelEvent(ItemsControl _lv, bool newValue) {
            var _sv = _lv.Template?.FindName("PART_ItemHost", _lv) as ScrollViewer;
            // ItemsControl沒有ScrollViewer
            if (_sv == null) {
                _lv.PreviewMouseWheel -= OnLVPreviewMouseWheel;
                if (newValue) {
                    _lv.PreviewMouseWheel += OnLVPreviewMouseWheel;
                }
            } else {
                _sv.PreviewMouseWheel -= OnSVPreviewMouseWheel;
                if (newValue) {
                    _sv.PreviewMouseWheel += OnSVPreviewMouseWheel;
                }
            }
        }

        private static void OnLVPreviewMouseWheel(object sender, MouseWheelEventArgs e) {
            var parentScrollViewer = GetParent<ScrollViewer>(sender as DependencyObject);

            parentScrollViewer?.RaiseEvent(new MouseWheelEventArgs(e.MouseDevice, e.Timestamp, e.Delta) {
                RoutedEvent = UIElement.MouseWheelEvent,
                Source = sender
            });
        }

        private static void OnSVPreviewMouseWheel(object sender, MouseWheelEventArgs e) {
            var _sv = sender as ScrollViewer;
            var parentScrollViewer = GetParent<ScrollViewer>(_sv);
            if (parentScrollViewer != null) {
                if (_sv.ScrollableHeight <= 0) {
                    parentScrollViewer?.RaiseEvent(new MouseWheelEventArgs(e.MouseDevice, e.Timestamp, e.Delta) {
                        RoutedEvent = UIElement.MouseWheelEvent,
                        Source = sender
                    });
                } else {
                    if (e.Delta > 0) {
                        if (_sv.VerticalOffset == 0) {
                            parentScrollViewer?.RaiseEvent(new MouseWheelEventArgs(e.MouseDevice, e.Timestamp, e.Delta) {
                                RoutedEvent = UIElement.MouseWheelEvent,
                                Source = sender
                            });
                        }
                    } else if (e.Delta < 0) {
                        if (_sv.VerticalOffset == _sv.ScrollableHeight) {
                            if (parentScrollViewer.VerticalOffset < parentScrollViewer.ScrollableHeight) {
                                parentScrollViewer?.RaiseEvent(new MouseWheelEventArgs(e.MouseDevice, e.Timestamp, e.Delta) {
                                    RoutedEvent = UIElement.MouseWheelEvent,
                                    Source = sender
                                });
                            }
                        }
                    }
                }
            }
        }

        private static T GetParent<T>(DependencyObject obj) where T : FrameworkElement {
            if (obj == null) return null;

            var parent = VisualTreeHelper.GetParent(obj);
            var TParent = parent as T;

            return parent == null ? null : (TParent != null ? TParent : GetParent<T>(parent));
        }
        #endregion

        #region ListView水平滾動
        public static void SetBindingScrollViewer(DependencyObject obj, bool value) => obj.SetValue(BindingScrollViewerProperty, value);
        public static readonly DependencyProperty BindingScrollViewerProperty = DependencyProperty.RegisterAttached("BindingScrollViewer", typeof(bool), typeof(ListViewSkin), new FrameworkPropertyMetadata(false, (sender, e) => {
            var _lv = sender as ListView;
            if (_lv != null) {
                if (!_lv.IsLoaded) {
                    _lv.Loaded += (sender0, e0) => BindingScrollViewer(_lv);
                } else {
                    BindingScrollViewer(_lv);
                }
            }
        }));

        private static void BindingScrollViewer(ListView _lv) {
            var _sv = _lv.Template.FindName("PART_ItemHost", _lv) as ScrollViewer;
            if (_sv != null) {
                SetScrollViewer(_lv, _sv);
                SetListView(_sv, _lv);
                _sv.ScrollChanged += OnScrollChanged;
                _sv.ScrollChanged += OnScrollChanged;
            }
        }

        private static void OnScrollChanged(object sender, ScrollChangedEventArgs e) {
            var _sv = sender as ScrollViewer;
            var _lv = GetListView(_sv);
            if (_lv != null) {
                _lv.SetValue(ScrollableWidthProperty, _sv.ScrollableWidth);
                _lv.SetValue(ViewportWidthProperty, _sv.ViewportWidth);
                _lv.SetValue(HorizontalOffsetProperty, _sv.HorizontalOffset);
            }
        }

        private static ListView GetListView(DependencyObject obj) => (ListView)obj.GetValue(ListViewProperty);
        private static void SetListView(DependencyObject obj, ListView value) => obj.SetValue(ListViewProperty, value);
        private static readonly DependencyProperty ListViewProperty = DependencyProperty.RegisterAttached("ListView", typeof(ListView), typeof(ListViewSkin));

        private static ScrollViewer GetScrollViewer(DependencyObject obj) => (ScrollViewer)obj.GetValue(ScrollViewerProperty);
        private static void SetScrollViewer(DependencyObject obj, ScrollViewer value) => obj.SetValue(ScrollViewerProperty, value);
        private static readonly DependencyProperty ScrollViewerProperty = DependencyProperty.RegisterAttached("ScrollViewer", typeof(ScrollViewer), typeof(ListViewSkin));

        public static double GetScrollableWidth(DependencyObject obj) => (double)obj.GetValue(ScrollableWidthProperty);
        public static void SetScrollableWidth(DependencyObject obj, double value) => obj.SetValue(ScrollableWidthProperty, value);
        public static readonly DependencyProperty ScrollableWidthProperty = DependencyProperty.RegisterAttached("ScrollableWidth", typeof(double), typeof(ListViewSkin));

        public static double GetViewportWidth(DependencyObject obj) => (double)obj.GetValue(ViewportWidthProperty);
        public static void SetViewportWidth(DependencyObject obj, double value) => obj.SetValue(ViewportWidthProperty, value);
        public static readonly DependencyProperty ViewportWidthProperty = DependencyProperty.RegisterAttached("ViewportWidth", typeof(double), typeof(ListViewSkin));

        public static double GetHorizontalOffset(DependencyObject obj) => (double)obj.GetValue(HorizontalOffsetProperty);
        public static void SetHorizontalOffset(DependencyObject obj, double value) => obj.SetValue(HorizontalOffsetProperty, value);
        public static readonly DependencyProperty HorizontalOffsetProperty = DependencyProperty.RegisterAttached("HorizontalOffset", typeof(double), typeof(ListViewSkin), new FrameworkPropertyMetadata((sender, e) => {
            var _obj = sender as DependencyObject;
            if (_obj != null)
                GetScrollViewer(_obj)?.ScrollToHorizontalOffset((double)e.NewValue);
        }));
        #endregion

        #region ListView表頭實際寬度
        // 列頭總寬度
        public static double GetGridViewHeaderRowActualWidth(DependencyObject obj) => (double)obj.GetValue(GridViewHeaderRowActualWidthProperty);
        public static void SetGridViewHeaderRowActualWidth(DependencyObject obj, double value) => obj.SetValue(GridViewHeaderRowActualWidthProperty, value);
        public static readonly DependencyProperty GridViewHeaderRowActualWidthProperty = DependencyProperty.RegisterAttached("GridViewHeaderRowActualWidth", typeof(double), typeof(ListViewSkin));
        #endregion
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

        #region ListViewItem Content VerticalAlignment(system default center)
        public static VerticalAlignment GetContentVerticalAlignment(DependencyObject obj) => (VerticalAlignment)obj.GetValue(ContentVerticalAlignmentProperty);
        public static void SetContentVerticalAlignment(DependencyObject obj, VerticalAlignment value) => obj.SetValue(ContentVerticalAlignmentProperty, value);
        public static readonly DependencyProperty ContentVerticalAlignmentProperty = DependencyProperty.RegisterAttached("ContentVerticalAlignment", typeof(VerticalAlignment), typeof(ListViewItem), new FrameworkPropertyMetadata(VerticalAlignment.Center, (sender, e) => {
            var fe = sender as FrameworkElement;
            if (fe != null) {
                if (fe.IsLoaded)
                    SetVerticalAlignment(fe, (VerticalAlignment)e.NewValue);
                else
                    fe.Loaded += (sender0, e0) => SetVerticalAlignment(fe, (VerticalAlignment)e.NewValue);
            }
        }));

        private static void SetVerticalAlignment(FrameworkElement fe, VerticalAlignment alignment) {
            if (fe != null) {
                if (fe is GridViewRowPresenter) {
                    foreach (var item in LogicalTreeHelper.GetChildren(fe)) {
                        var cell = item as FrameworkElement;
                        if (cell != null)
                            cell.VerticalAlignment = alignment;
                    }
                } else {
                    fe.VerticalAlignment = alignment;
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
        // 是否可以調整列寬
        public static bool GetCanResizeColumn(DependencyObject obj) => (bool)obj.GetValue(CanResizeColumnProperty);
        public static void SetCanResizeColumn(DependencyObject obj, bool value) => obj.SetValue(CanResizeColumnProperty, value);
        public static readonly DependencyProperty CanResizeColumnProperty = DependencyProperty.RegisterAttached("CanResizeColumn", typeof(bool), typeof(GridViewHeader), new FrameworkPropertyMetadata(true));

        // 列頭背景顏色
        public static Brush GetBackground(DependencyObject obj) => (Brush)obj.GetValue(BackgroundProperty);
        public static void SetBackground(DependencyObject obj, Brush value) => obj.SetValue(BackgroundProperty, value);
        public static readonly DependencyProperty BackgroundProperty = DependencyProperty.Register("Background", typeof(Brush), typeof(GridViewHeader));

        // 列頭實體顏色
        public static Brush GetForeground(DependencyObject obj) => (Brush)obj.GetValue(ForegroundProperty);
        public static void SetForeground(DependencyObject obj, Brush value) => obj.SetValue(ForegroundProperty, value);
        public static readonly DependencyProperty ForegroundProperty = DependencyProperty.Register("Foreground", typeof(Brush), typeof(GridViewHeader));

        // 監聽列頭總寬度
        public static bool GetListenHeaderRowSizeChanged(DependencyObject obj) => (bool)obj.GetValue(ListenHeaderRowSizeChangedProperty);
        public static void SetListenHeaderRowSizeChanged(DependencyObject obj, bool value) => obj.SetValue(ListenHeaderRowSizeChangedProperty, value);
        public static readonly DependencyProperty ListenHeaderRowSizeChangedProperty = DependencyProperty.RegisterAttached("ListenHeaderRowSizeChanged", typeof(bool), typeof(GridViewHeader), new FrameworkPropertyMetadata((sender, e) => {
            var header = sender as GridViewHeaderRowPresenter;
            if (header != null) {
                header.SizeChanged -= GridViewHeaderRowPresenter_SizeChaged;
                if ((bool)e.NewValue)
                    header.SizeChanged += GridViewHeaderRowPresenter_SizeChaged;
            }
        }));

        // 列頭總寬度
        public static double GetHeaderRowActualWidth(DependencyObject obj) => (double)obj.GetValue(HeaderRowActualWidthProperty);
        public static void SetHeaderRowActualWidth(DependencyObject obj, double value) => obj.SetValue(HeaderRowActualWidthProperty, value);
        public static readonly DependencyProperty HeaderRowActualWidthProperty = DependencyProperty.RegisterAttached("HeaderRowActualWidth", typeof(double), typeof(GridViewHeader));

        private static void GridViewHeaderRowPresenter_SizeChaged(object sender, SizeChangedEventArgs e) {
            var header = sender as GridViewHeaderRowPresenter;
            if (header != null) {
                if (header.IsLoaded)
                    SetHeaderRowActualWidth(header, header.ActualWidth);
                else
                    header.Loaded += (s1, e1) => SetHeaderRowActualWidth(header, header.ActualWidth);
            }
        }
    }

    public static class GridViewColumn {
        public static bool GetIsVisible(DependencyObject obj) => (bool)obj.GetValue(IsVisibleProperty);
        public static void SetIsVisible(DependencyObject obj, bool value) => obj.SetValue(IsVisibleProperty, value);
        public static readonly DependencyProperty IsVisibleProperty = DependencyProperty.RegisterAttached("IsVisible", typeof(bool), typeof(GridViewColumn), new PropertyMetadata(true, (sender, e) => {
            var _newValue = (bool)e.NewValue;
            var _column = sender as System.Windows.Controls.GridViewColumn;

            if (_column != null) {
                _column.Width = _newValue ? double.NaN : 0;
            }
        }));
    }

    public static class GridViewColumnHeader {
        public static bool GetIsVisible(DependencyObject obj) => (bool)obj.GetValue(IsVisibleProperty);
        public static void SetIsVisible(DependencyObject obj, bool value) => obj.SetValue(IsVisibleProperty, value);
        public static readonly DependencyProperty IsVisibleProperty = DependencyProperty.RegisterAttached("IsVisible", typeof(bool), typeof(GridViewColumnHeader), new PropertyMetadata(true, (sender, e) => {
            var _newValue = (bool)e.NewValue;
            var _header = sender as System.Windows.Controls.GridViewColumnHeader;

            if (_header != null) {
                _header.Visibility = _newValue ? Visibility.Visible : Visibility.Collapsed;
            }
        }));
    }
}
