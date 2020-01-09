namespace System.Windows.Controls {
    [TemplatePart(Name = "PART_Header", Type = typeof(GridViewHeaderRowPresenter))]
    public class TreeListView : TreeView {
        public static readonly DependencyProperty HierarchicalIndentProperty = DependencyProperty.Register("HierarchicalIndent", typeof(double), typeof(TreeListView), new PropertyMetadata(0.0));
        public double HierarchicalIndent {
            get { return (double)this.GetValue(HierarchicalIndentProperty); }
            set { this.SetValue(HierarchicalIndentProperty, value); }
        }

        public static readonly DependencyProperty ViewProperty = DependencyProperty.Register("View", typeof(GridViewColumnCollection), typeof(TreeListView), new PropertyMetadata(new GridViewColumnCollection(), (sender, e) => {
            (sender as TreeListView).ApplyTreeListView();
        }));
        public GridViewColumnCollection View {
            get { return (GridViewColumnCollection)this.GetValue(ViewProperty); }
            set { this.SetValue(ViewProperty, value); }
        }

        static TreeListView() {
            DefaultStyleKeyProperty.OverrideMetadata(typeof(TreeListView), new FrameworkPropertyMetadata(typeof(TreeListView)));
        }

        public TreeListView() {
            this.View?.Clear();
            this.Unloaded += (sender, e) => this.View = null; // 此處不能用Clear（依賴屬性、引用類型）
        }

        protected override DependencyObject GetContainerForItemOverride() {
            return new TreeListViewItem();
        }

        protected override bool IsItemItsOwnContainerOverride(object item) {
            return item is TreeListViewItem;
        }

        public override void OnApplyTemplate() {
            base.OnApplyTemplate();
            this.ApplyTreeListView();
        }

        private void ApplyTreeListView() {
            var gridview = this.GetTemplateChild("PART_Header") as GridViewHeaderRowPresenter;
            if (gridview != null) {
                gridview.Columns = this.View;
            }
        }
    }
}
