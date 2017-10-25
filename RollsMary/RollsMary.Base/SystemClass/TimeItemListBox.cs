using System.Windows.Controls;
using Xceed.Wpf.Toolkit;

namespace RollsMary.Base.SystemClass {
    public class TimeItemListBox : ListBox {
        public TimeItemListBox() {
            TimePicker tp = new TimePicker();
            tp.TimeInterval = new System.TimeSpan(30, 0, 0);
            this.ItemsSource = tp.GenerateTimeListItemsSource();
        }
    }
}
