using System.Collections;
using System.Windows;
using System.Windows.Documents;
using System.Windows.Media;

namespace RollsMary.Share.Behavior {
    class SortAdorner : Adorner {
        public UIElement Child { get; }

        public SortAdorner(UIElement element, UIElement child) : base(element) {
            this.Child = child;
            AddLogicalChild(child);
            AddVisualChild(child);
        }

        protected override int VisualChildrenCount => 1;

        protected override Visual GetVisualChild(int index) => this.Child;

        protected override IEnumerator LogicalChildren => new[] { this.Child }.GetEnumerator();

        protected override Size ArrangeOverride(Size finalSize) {
            this.Child.Arrange(new Rect(finalSize));
            return finalSize;
        }

        protected override Size MeasureOverride(Size constraint) {
            this.Child.Measure(constraint);
            return AdornedElement.RenderSize;
        }
    }
}
