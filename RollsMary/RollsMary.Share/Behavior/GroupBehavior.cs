using System;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Interactivity;

namespace RollsMary.Share.Behavior {
    public class GroupBehavior : Behavior<ItemsControl> {
        public static readonly DependencyProperty PropertyNameProperty = DependencyProperty.Register("PropertyName", typeof(string), typeof(GroupBehavior));
        public string PropertyName {
            get { return (string)this.GetValue(PropertyNameProperty); }
            set { this.SetValue(PropertyNameProperty, value); }
        }

        public static readonly DependencyProperty ConverterProeprty = DependencyProperty.Register("Converter", typeof(IValueConverter), typeof(GroupBehavior));
        public IValueConverter Converter {
            get { return (IValueConverter)this.GetValue(ConverterProeprty); }
            set { this.SetValue(ConverterProeprty, value); }
        }

        public static readonly DependencyProperty StringComparisonProperty = DependencyProperty.Register("StringComparison", typeof(StringComparison), typeof(GroupBehavior));
        public StringComparison StringComparison {
            get { return (StringComparison)this.GetValue(StringComparisonProperty); }
            set { this.SetValue(StringComparisonProperty, value); }
        }

        protected override void OnAttached() {
            base.OnAttached();

        }

        protected override void OnDetaching() {
            base.OnDetaching();
            this.AssociatedObject.Items.GroupDescriptions.Clear();
        }

        private void SetSort(string propertyName, IValueConverter converter, StringComparison stringComparison) {
            if (!string.IsNullOrWhiteSpace(propertyName) && this.AssociatedObject != null) {
                var gd = this.AssociatedObject.Items.GroupDescriptions.Where(item => (item as PropertyGroupDescription)?.PropertyName == propertyName).ToArray();
                foreach (var item in gd)
                    this.AssociatedObject.Items.GroupDescriptions.Remove(item);

                this.AssociatedObject.Items.GroupDescriptions.Add(new PropertyGroupDescription(propertyName, converter, stringComparison));
            }
        }
    }
}
