using RollsMary.Base.View;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.BPlay.View {
    /// <summary>
    /// Interaction logic for SettleItemSetLstView.xaml
    /// </summary>
    public partial class BPlaySettleItemSetLstView : BaseCore {
        public BPlaySettleItemSetLstView() {
            this.DataContext = ViewModel.ViewModelLocator.BPlaySettleItemSetLst(null);
            InitializeComponent();
        }

        public BPlaySettleItemSetLstView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.BPlaySettleItemSetLst(pKey);
            InitializeComponent();
        }

        private void ListViewEx_Loaded(object sender, RoutedEventArgs e) {
            foreach (GridViewColumn item in ((GridView)listFirstPage.View).Columns) {
                ((GridView)this.listLastPage.View).Columns.Add(CloneUsingXaml(item) as GridViewColumn);
            }
        }


        private GridViewColumn CloneUsingXaml(GridViewColumn o) {
            GridViewColumn _new = new GridViewColumn();
            _new.HeaderStringFormat = o.HeaderStringFormat;
            _new.DisplayMemberBinding = o.DisplayMemberBinding;
            _new.HeaderContainerStyle = o.HeaderContainerStyle;
            _new.HeaderTemplateSelector = o.HeaderTemplateSelector;
            _new.Header = o.Header;
            _new.HeaderTemplate = o.HeaderTemplate;
            _new.CellTemplate = o.CellTemplate;
            _new.Width = o.Width;
            return _new;

        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BPlaySettleItemSetLst(null);
        }

    }
}
