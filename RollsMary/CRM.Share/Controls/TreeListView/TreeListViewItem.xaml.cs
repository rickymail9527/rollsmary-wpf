using System.Windows.Data;

namespace System.Windows.Controls {
    [TemplatePart(Name = "PART_Header", Type = typeof(GridViewRowPresenter))]
    public class TreeListViewItem : TreeViewItem {
        //Item's hierarchy in the tree
        public int Level => (ItemsControlFromItemContainer(this) as TreeListViewItem)?.Level + 1 ?? 0;

        public double Indent => (double)this.GetValue(IndentProperty);
        public static readonly DependencyProperty IndentProperty = DependencyProperty.Register("Indent", typeof(double), typeof(TreeListViewItem));

        static TreeListViewItem() {
            DefaultStyleKeyProperty.OverrideMetadata(typeof(TreeListViewItem), new FrameworkPropertyMetadata(typeof(TreeListViewItem)));
        }

        public TreeListViewItem() {
            this.Loaded += (sender, e) => {
                MultiBinding binding = new MultiBinding();
                binding.Bindings.Add(new Binding {
                    Path = new PropertyPath("HierarchicalIndent"),
                    Mode = BindingMode.OneWay,
                    RelativeSource = new RelativeSource {
                        AncestorType = typeof(TreeListView),
                        AncestorLevel = 1,
                        Mode = RelativeSourceMode.FindAncestor
                    }
                });
                binding.Bindings.Add(new Binding {
                    Path = new PropertyPath("Level"),
                    Mode = BindingMode.OneWay,
                    RelativeSource = new RelativeSource {
                        Mode = RelativeSourceMode.Self
                    }
                });
                binding.Converter = new IndentConverter();
                this.SetBinding(IndentProperty, binding);
            };
        }

        protected override DependencyObject GetContainerForItemOverride() {
            return new TreeListViewItem();
        }

        protected override bool IsItemItsOwnContainerOverride(object item) {
            return item is TreeListViewItem;
        }

        public override void OnApplyTemplate() {
            base.OnApplyTemplate();

            var gridview = this.GetTemplateChild("PART_Header") as GridViewRowPresenter;
            if (gridview != null) {
                gridview.SetBinding(GridViewRowPresenter.ColumnsProperty, new Binding { Path = new PropertyPath("View"), RelativeSource = new RelativeSource { AncestorType = typeof(TreeListView) } });
            }
        }
    }
}
