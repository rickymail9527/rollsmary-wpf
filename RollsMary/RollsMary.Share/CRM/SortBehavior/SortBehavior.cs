using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Interactivity;
using System.Windows.Media;

namespace RollsMary.Share.Behavior {
    public class SortBehavior : Behavior<ItemsControl> {
        #region 列排序
        private static SortAdorner GetSortAdorner(DependencyObject obj) => (SortAdorner)obj.GetValue(SortAdornerProperty);
        private static void SetSortAdorner(DependencyObject obj, SortAdorner value) => obj.SetValue(SortAdornerProperty, value);
        private static readonly DependencyProperty SortAdornerProperty = DependencyProperty.RegisterAttached("SortAdorner", typeof(SortAdorner), typeof(SortBehavior));

        public static string GetSortProperty(DependencyObject obj) => (string)obj.GetValue(SortPropertyProperty);
        public static void SetSortProperty(DependencyObject obj, string value) => obj.SetValue(SortPropertyProperty, value);
        public static readonly DependencyProperty SortPropertyProperty = DependencyProperty.RegisterAttached("SortProperty", typeof(string), typeof(SortBehavior), new FrameworkPropertyMetadata((sender, e) => {
            var header = sender as GridViewColumnHeader;
            if (header != null) {
                if (header.IsLoaded)
                    OnSortPropertyChanged(header, e);
                else
                    header.Loaded += (s0, e0) => OnSortPropertyChanged(header, e);
            }
        }));

        public static SortMethod GetSortMethod(DependencyObject obj) => (SortMethod)obj.GetValue(SortMethodProperty);
        public static void SetSortMethod(DependencyObject obj, SortMethod value) => obj.SetValue(SortMethodProperty, value);
        public static readonly DependencyProperty SortMethodProperty = DependencyProperty.RegisterAttached("SortMethod", typeof(SortMethod), typeof(SortBehavior), new PropertyMetadata(SortMethod.Default, (sender, e) => {
            var header = sender as GridViewColumnHeader;
            if (header != null) {
                if (header.IsLoaded)
                    OnSortPropertyChanged(header, e);
                else
                    header.Loaded += (s0, e0) => OnSortPropertyChanged(header, e);
            }
        }));

        public static ICommand GetSortCommand(DependencyObject obj) => (ICommand)obj.GetValue(SortCommandProperty);
        public static void SetSortCommand(DependencyObject obj, ICommand value) => obj.SetValue(SortCommandProperty, value);
        public static readonly DependencyProperty SortCommandProperty = DependencyProperty.RegisterAttached("SortCommand", typeof(ICommand), typeof(SortBehavior));

        private static void OnSortPropertyChanged(GridViewColumnHeader header, DependencyPropertyChangedEventArgs e) {
            var listView = GetParent<ListView>(header);
            if (header != null && listView != null) {
                var newValue = e.NewValue?.ToString();
                var sortAdorner = GetSortAdorner(header);
                if (!string.IsNullOrWhiteSpace(newValue) && sortAdorner == null) {
                    var sortDirector = new SortButton();
                    sortAdorner = new SortAdorner(header, sortDirector);
                    SetSortAdorner(header, sortAdorner);
                    AdornerLayer.GetAdornerLayer(header).Add(sortAdorner);

                    sortDirector.Click += (sender0, e0) => {
                        listView.Items.SortDescriptions.Clear();
                        var propertyName = header.GetValue(SortPropertyProperty) as string;
                        if (string.IsNullOrWhiteSpace(propertyName))
                            propertyName = header.Column.GetValue(SortPropertyProperty) as string;

                        var direction = (sortAdorner.Child as SortButton).SortDirection;

                        // 默認排序規則，排序屬性不能為空
                        // 人工排序，排序屬性可以為空（多屬性排序）
                        if (GetSortMethod(header) == SortMethod.Default) {
                            if (!string.IsNullOrWhiteSpace(propertyName)) {
                                listView.Items.SortDescriptions.Clear();
                                listView.Items.SortDescriptions.Add(new SortDescription(propertyName, direction));
                            }
                        } else {
                            var command = GetSortCommand(header);
                            command?.Execute(new { ListView = listView, PropertyName = propertyName, Direction = direction });
                        }
                    };
                }
            }
        }

        private static T GetParent<T>(DependencyObject obj) where T : DependencyObject {
            if (obj == null) return null;

            var parent = VisualTreeHelper.GetParent(obj);
            var TParent = parent as T;

            return parent == null ? null : (TParent != null ? TParent : GetParent<T>(parent));
        }
        #endregion

        #region 集合加載默認排序規則
        public static readonly DependencyProperty PropertyNameProperty = DependencyProperty.Register("PropertyName", typeof(string), typeof(SortBehavior));
        public string PropertyName {
            get { return (string)this.GetValue(PropertyNameProperty); }
            set { this.SetValue(PropertyNameProperty, value); }
        }

        public static readonly DependencyProperty DirectionProperty = DependencyProperty.Register("Direction", typeof(ListSortDirection), typeof(SortBehavior));
        public ListSortDirection Direction {
            get { return (ListSortDirection)this.GetValue(DirectionProperty); }
            set { this.SetValue(DirectionProperty, value); }
        }

        protected override void OnAttached() {
            base.OnAttached();
            this.SetSort(this.PropertyName, this.Direction);
        }

        protected override void OnDetaching() {
            base.OnDetaching();
            this.AssociatedObject.Items.SortDescriptions.Clear();
        }

        private void SetSort(string propertyName, ListSortDirection direction) {
            if (!string.IsNullOrWhiteSpace(propertyName) && this.AssociatedObject != null) {
                var sd = this.AssociatedObject.Items.SortDescriptions.Where(item => item.PropertyName == propertyName).ToArray();
                foreach (var item in sd)
                    this.AssociatedObject.Items.SortDescriptions.Remove(item);

                this.AssociatedObject.Items.SortDescriptions.Add(new SortDescription(propertyName, direction));
            }
        }
        #endregion
    }

    public enum SortMethod : byte {
        Default,
        Manual
    }
}
