using System.Collections;
using System.Collections.Specialized;
using System.Reflection;
using System.Text;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Share.CRM.Controls {
    [TemplatePart(Name = "PART_ListBox", Type = typeof(ListBox))]
    public class MultiComboBox : ComboBox {
        private ListBox listBox;

        public Style SelectedItemStyle {
            get { return (Style)this.GetValue(SelectedItemStyleProperty); }
            set { this.SetValue(SelectedItemStyleProperty, value); }
        }
        public static readonly DependencyProperty SelectedItemStyleProperty = DependencyProperty.Register("SelectedItemStyle", typeof(Style), typeof(MultiComboBox));

        public IList SelectedItems {
            get { return (IList)this.GetValue(SelectedItemsProperty); }
            set { this.SetValue(SelectedItemsProperty, value); }
        }
        public static readonly DependencyProperty SelectedItemsProperty = DependencyProperty.Register("SelectedItems", typeof(IList), typeof(MultiComboBox),
            new FrameworkPropertyMetadata((sender, e) => {
                var multiComboBox = (MultiComboBox)sender;
                if (multiComboBox.listBox != null && multiComboBox.listBox.SelectionMode == SelectionMode.Multiple) {
                    multiComboBox.listBox.SelectionChanged -= multiComboBox.OnSelectionChanged;

                    // 初始化揀選的Item
                    multiComboBox.listBox.UnselectAll();
                    var _list = e.NewValue as IList;
                    if (_list != null) {
                        foreach (var item in _list) {
                            if (!multiComboBox.listBox.SelectedItems.Contains(item)) {
                                multiComboBox.listBox.SelectedItems.Add(item);
                            }
                        }
                    }

                    multiComboBox.listBox.SelectionChanged += multiComboBox.OnSelectionChanged;
                }

                // ObservableCollection CollectionChanged Event
                var _event = e.NewValue?.GetType().GetEvent("CollectionChanged", BindingFlags.Instance | BindingFlags.Public);
                if (_event != null) {
                    var _handler = new NotifyCollectionChangedEventHandler(multiComboBox.OnNotifyCollectionChangedEventHandler);
                    _event.RemoveEventHandler(e.NewValue, _handler);
                    _event.AddEventHandler(e.NewValue, _handler);
                }
            }));

        static MultiComboBox() {
            DefaultStyleKeyProperty.OverrideMetadata(typeof(MultiComboBox), new FrameworkPropertyMetadata(typeof(MultiComboBox)));
        }

        public override string ToString() {
            var sb = new StringBuilder();

            if (this.SelectedItems != null) {
                foreach (var item in this.SelectedItems) {
                    sb.Append(item.ToString()).Append(",");
                }
            }

            return sb.ToString().TrimEnd(',');
        }

        public override void OnApplyTemplate() {
            base.OnApplyTemplate();

            // 初始化揀選的Item
            this.listBox = this.GetTemplateChild("PART_ListBox") as ListBox;
            if (this.listBox != null) {
                this.listBox.SelectionMode = SelectionMode.Multiple;
                this.listBox.SelectionChanged -= OnSelectionChanged;

                this.listBox.UnselectAll();

                if (this.SelectedItems != null) {
                    foreach (var item in this.SelectedItems) {
                        this.listBox.SelectedItems.Add(item);
                    }
                }

                this.listBox.SelectionChanged += OnSelectionChanged;
            }
        }

        private void OnSelectionChanged(object sender, SelectionChangedEventArgs e) {
            if (this.SelectedItems != null) {
                foreach (var item in e.AddedItems) {
                    if (!this.SelectedItems.Contains(item)) {
                        this.SelectedItems.Add(item);
                    }
                }

                foreach (var item in e.RemovedItems) {
                    if (this.SelectedItems.Contains(item)) {
                        this.SelectedItems.Remove(item);
                    }
                }
            }
        }

        private void OnNotifyCollectionChangedEventHandler(object sender, NotifyCollectionChangedEventArgs e) {
            if (this.listBox != null) {
                this.listBox.SelectionChanged -= this.OnSelectionChanged;

                if (e.OldItems != null) {
                    foreach (var item in e.OldItems) {
                        if (this.listBox.SelectedItems.Contains(item)) {
                            this.listBox.SelectedItems.Remove(item);
                        }
                    }
                }

                if (e.NewItems != null) {
                    foreach (var item in e.NewItems) {
                        if (!this.listBox.SelectedItems.Contains(item)) {
                            this.listBox.SelectedItems.Add(item);
                        }
                    }
                }

                this.listBox.SelectionChanged += this.OnSelectionChanged;
            }
        }

        public virtual void SelectedAll() {
            this.listBox.SelectAll();
        }

        public virtual void UnselectAll() {
            this.listBox.UnselectAll();
        }

        public virtual void Select(object item) {
            if (this.listBox != null) {
                if (!this.listBox.SelectedItems.Contains(item)) {
                    this.listBox.SelectedItems.Add(item);
                }
            }
        }

        public virtual void Unselect(object item) {
            if (this.listBox != null) {
                if (this.listBox.SelectedItems.Contains(item)) {
                    this.listBox.SelectedItems.Remove(item);
                }
            }
        }
    }
}
