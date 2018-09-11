using System.ComponentModel;
using System.Windows;
using System.Windows.Controls.Primitives;

namespace RollsMary.Share.Behavior {
    public class SortButton : ButtonBase {
        public static readonly DependencyProperty SortDirectionProperty = DependencyProperty.Register("SortDirection", typeof(ListSortDirection), typeof(SortButton));
        public ListSortDirection SortDirection {
            get { return (ListSortDirection)this.GetValue(SortDirectionProperty); }
            private set { this.SetValue(SortDirectionProperty, value); }
        }

        static SortButton() {
            DefaultStyleKeyProperty.OverrideMetadata(typeof(SortButton), new FrameworkPropertyMetadata(typeof(SortButton)));
        }

        protected override void OnClick() {
            base.OnClick();

            this.SortDirection = this.SortDirection == ListSortDirection.Descending ? ListSortDirection.Ascending : ListSortDirection.Descending;
        }
    }
}
