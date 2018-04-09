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
        #region 排序
        private static SortAdorner GetSortAdorner(DependencyObject obj) => (SortAdorner)obj.GetValue(SortAdornerProperty);
        private static void SetSortAdorner(DependencyObject obj, SortAdorner value) => obj.SetValue(SortAdornerProperty, value);
        private static readonly DependencyProperty SortAdornerProperty = DependencyProperty.RegisterAttached("SortAdorner", typeof(SortAdorner), typeof(SortBehavior));

        public static string GetSortProperty(DependencyObject obj) => (string)obj.GetValue(SortPropertyProperty);
        public static void SetSortProperty(DependencyObject obj, string value) => obj.SetValue(SortPropertyProperty, value);
        public static readonly DependencyProperty SortPropertyProperty = DependencyProperty.RegisterAttached("SortProperty", typeof(string), typeof(SortBehavior));

        public static bool GetSortHeader(DependencyObject obj) => (bool)obj.GetValue(SortHeaderProperty);
        public static void SetSortHeader(DependencyObject obj, bool value) => obj.SetValue(SortHeaderProperty, value);
        public static readonly DependencyProperty SortHeaderProperty = DependencyProperty.RegisterAttached("SortHeader", typeof(bool), typeof(SortBehavior), new FrameworkPropertyMetadata((sender, e) => {
            var header = sender as GridViewColumnHeader;
            if (header != null) {
                if (header.IsLoaded)
                    OnSortHeaderPropertyChanged(sender, e);
                else
                    header.Loaded += (s0, e0) => OnSortHeaderPropertyChanged(sender, e);
            }
        }));

        public static SortMethod GetSortMethod(DependencyObject obj) => (SortMethod)obj.GetValue(SortMethodProperty);
        public static void SetSortMethod(DependencyObject obj, SortMethod value) => obj.SetValue(SortMethodProperty, value);
        public static readonly DependencyProperty SortMethodProperty = DependencyProperty.RegisterAttached("SortMethod", typeof(SortMethod), typeof(SortBehavior));

        public static ICommand GetSortCommand(DependencyObject obj) => (ICommand)obj.GetValue(SortCommandProperty);
        public static void SetSortCommand(DependencyObject obj, ICommand value) => obj.SetValue(SortCommandProperty, value);
        public static readonly DependencyProperty SortCommandProperty = DependencyProperty.RegisterAttached("SortCommand", typeof(ICommand), typeof(SortBehavior));

        private static void OnSortHeaderPropertyChanged(object sender, DependencyPropertyChangedEventArgs e) {
            var header = (sender as GridViewColumnHeader);
            var listView = GetParent<ListView>(header);
            if (header != null && listView != null) {
                var newValue = (bool)e.NewValue;
                var sortAdorner = GetSortAdorner(header);
                if (newValue && sortAdorner == null) {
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

                        if (!string.IsNullOrWhiteSpace(propertyName)) {
                            if (GetSortMethod(header) == SortMethod.Default) {
                                listView.Items.SortDescriptions.Clear();
                                listView.Items.SortDescriptions.Add(new SortDescription(propertyName, direction));
                            } else {
                                var command = GetSortCommand(header);
                                command?.Execute(new { PropertyName = propertyName, Direction = direction });
                            }
                        }
                    };
                } else {
                    if (!newValue && sortAdorner != null)
                        AdornerLayer.GetAdornerLayer(header).Add(sortAdorner);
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
    }
}
