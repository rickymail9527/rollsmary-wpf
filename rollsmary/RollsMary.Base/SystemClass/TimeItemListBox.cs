using System;
using System.Windows.Controls;
using Xceed.Wpf.Toolkit;

namespace RollsMary.Base.SystemClass {
    public class TimeItemListBox : ListBox {
        private static TimePicker tp = new TimePicker();

        private TimeSpan __Interval;
        public TimeSpan Interval {
            get {
                return __Interval;
            }
            set {
                __Interval = value;
                if (this.ItemsSource == null || this.Items.Count == 0)
                    InitTimePicker();
            }
        }

        private void InitTimePicker() {
            tp.TimeInterval = Interval;
            this.ItemsSource = tp.GenerateTimeListItemsSource();
        }
    }
}
