using RollsMary.Base.View.UserControls;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.Base.SystemClass {

    public class GridViewSort {

        public enum EnumSortType {
            DEFAULT_SORT,
            AVAILABLE_SORT
        }

        public static readonly DependencyProperty CommandProperty =
            DependencyProperty.RegisterAttached(
                "Command",
                typeof(ICommand),
                typeof(GridViewSort),
                new UIPropertyMetadata(
                    null,
                    (o, e) => {
                        ItemsControl listView = o as ItemsControl;
                        if (listView != null) {
                            if (!GetDataSort(listView)) {
                                if (e.OldValue != null && e.NewValue == null) {
                                    listView.RemoveHandler(GridViewColumnHeader.ClickEvent, new RoutedEventHandler(ColumnHeader_Click));
                                }
                                if (e.OldValue == null && e.NewValue != null) {
                                    listView.AddHandler(GridViewColumnHeader.ClickEvent, new RoutedEventHandler(ColumnHeader_Click));
                                }
                            }
                        }
                    }
                )
            );

        public static readonly DependencyProperty DataSortProperty =
            DependencyProperty.RegisterAttached(
                "DataSort",
                typeof(bool),
                typeof(GridViewSort),
                new UIPropertyMetadata(
                    false,
                    (o, e) => {
                        ListView _listView = o as ListView;
                        if (_listView != null) {
                            if (GetCommand(_listView) == null) {
                                bool _oldValue = (bool)e.OldValue;
                                bool _newValue = (bool)e.NewValue;
                                if (_oldValue && !_newValue) {
                                    _listView.RemoveHandler(GridViewColumnHeader.ClickEvent, new RoutedEventHandler(ColumnHeader_Click));
                                }
                                if (!_oldValue && _newValue) {
                                    _listView.AddHandler(GridViewColumnHeader.ClickEvent, new RoutedEventHandler(ColumnHeader_Click));
                                }
                            }
                        }
                    }
                )
            );

        public static readonly DependencyProperty CheckAvailableProperty =
            DependencyProperty.RegisterAttached(
                "CheckAvailable",
                typeof(bool),
                typeof(GridViewSort),
                new UIPropertyMetadata(null)
            );

        public static readonly DependencyProperty PagerObjProperty =
            DependencyProperty.RegisterAttached(
               "PagerObj",
               typeof(UcPagerView),
               typeof(GridViewSort),
               new UIPropertyMetadata(
                   null,
                   (o, e) => {
                       UcPagerView _pagerView = e.NewValue as UcPagerView;
                       ListView _listView = o as ListView;

                       if (_pagerView != null && _listView != null) {
                           RefreshDefaultSorting(_listView);
                           if (GetCommand(_pagerView) == null) {
                           }
                       }
                   }
               )
           );

        public static readonly DependencyProperty PropertyNameProperty =
            DependencyProperty.RegisterAttached(
                "PropertyName",
                typeof(string),
                typeof(GridViewSort),
                new UIPropertyMetadata(null)
            );

        public static readonly DependencyProperty DataDetailsProperty =
           DependencyProperty.RegisterAttached(
               "DataDetailsFields",
               typeof(string),
               typeof(GridViewSort),
               new UIPropertyMetadata(
                   null,
                   (o, e) => {
                       ListView _listView = o as ListView;

                       if (_listView != null) {
                           RefreshDefaultSorting(_listView);
                       }
                   }
               )
           );

        #region Custom Query Property
        public static readonly DependencyProperty CustomQueryColumnSortProperty =
            DependencyProperty.RegisterAttached("CustomQueryColumnSort",
                typeof(string),
                typeof(GridViewSort),
                new UIPropertyMetadata(OnCustomQueryColumnSortChanged));

        public static readonly DependencyProperty CustomQueryColumnSortAcscProperty =
            DependencyProperty.RegisterAttached(
                "CustomQueryColumnSortAcsc",
                typeof(bool),
                typeof(GridViewSort),
                new UIPropertyMetadata(null)
                );
        #endregion

        public static readonly DependencyProperty DataSortAtTopProperty =
            DependencyProperty.RegisterAttached(
                "DataSortAtTop",
                typeof(string),
                typeof(GridViewSort),
                new UIPropertyMetadata(string.Empty)
                );

        public static ICommand GetCommand(DependencyObject obj) {
            return (ICommand)obj.GetValue(CommandProperty);
        }

        public static void SetCommand(DependencyObject obj, ICommand value) {
            obj.SetValue(CommandProperty, value);
        }

        public static bool GetDataSort(DependencyObject obj) {
            return (bool)obj.GetValue(DataSortProperty);
        }

        public static void SetDataSort(DependencyObject obj, bool value) {
            obj.SetValue(DataSortProperty, value);
        }

        public static bool GetCheckAvailable(DependencyObject obj) {
            return (bool)obj.GetValue(CheckAvailableProperty);
        }

        public static void SetCheckAvailable(DependencyObject obj, bool value) {
            obj.SetValue(CheckAvailableProperty, value);
        }

        public static UcPagerView GetPagerObj(DependencyObject obj) {
            return (UcPagerView)obj.GetValue(PagerObjProperty);
        }

        public static void SetPagerObj(DependencyObject obj, UcPagerView value) {
            obj.SetValue(PagerObjProperty, value);
        }

        public static string GetPropertyName(GridViewColumn pColumn) {
            if (pColumn == null || pColumn.DisplayMemberBinding == null || ((System.Windows.Data.Binding)pColumn.DisplayMemberBinding).Path == null)
                return "";

            return ((System.Windows.Data.Binding)pColumn.DisplayMemberBinding).Path.Path;
        }

        //public static string GetPropertyName(GridViewColumn pColumn, object pSender) {
        //    if (pColumn == null)
        //        return "";

        //    if (pColumn.DisplayMemberBinding == null || ((System.Windows.Data.Binding)pColumn.DisplayMemberBinding).Path == null) {
        //        foreach (TextBlock tb in FindVisualChildren<TextBlock>(pSender as DependencyObject)) {
        //            bool BreakHere = true;
        //        }

        //        return null;
        //    }
        //    else
        //        return ((System.Windows.Data.Binding)pColumn.DisplayMemberBinding).Path.Path;
        //}

        public static void SetPropertyName(DependencyObject obj, string value) {
            obj.SetValue(PropertyNameProperty, value);
        }

        public static string GetDataDetails(DependencyObject pObj, EnumSortType pSortType) {
            if (pObj.GetValue(DataDetailsProperty) as string == null)
                return "";

            List<string> _dataDetails = ((string)pObj.GetValue(DataDetailsProperty)).Split('|').Where(s => !string.IsNullOrEmpty(s)).ToList();

            if (_dataDetails.Any()) {
                List<Share.Models.FunctionSortModel> _fsmLst = SysInfo.FunctionSortList.Where(w => w.wFunctionCd == _dataDetails[0]).ToList();

                if (_dataDetails.Count() == 2)
                    _fsmLst = _fsmLst.Where(w => w.wDataType == _dataDetails[1]).ToList();

                if (pSortType == EnumSortType.AVAILABLE_SORT)
                    return _fsmLst.Select(s => s.wAvailableSort).FirstOrDefault() ?? "";
                else
                    return _fsmLst.Select(s => s.wDefaultSort).FirstOrDefault() ?? "";
            }

            return "";
        }

        public static void SetDataDetails(DependencyObject obj, string value) {
            obj.SetValue(DataDetailsProperty, value);
        }

        public static string GetCustomQueryColumnSort(DependencyObject obj) {
            return (string)obj.GetValue(CustomQueryColumnSortProperty);
        }

        public static void SetCustomQueryColumnSort(DependencyObject obj, bool value) {
            obj.SetValue(CustomQueryColumnSortProperty, value);
        }

        public static bool GetCustomQueryColumnSortAcsc(DependencyObject obj) {
            return (bool)obj.GetValue(CustomQueryColumnSortAcscProperty);
        }

        public static void SetCustomQueryColumnSortAcsc(DependencyObject obj, bool value) {
            obj.SetValue(CustomQueryColumnSortAcscProperty, value);
        }

        public static string GetDataSortAtTop(DependencyObject obj) {
            return (string)obj.GetValue(DataSortAtTopProperty);
        }

        public static void SetDataSortAtTop(DependencyObject obj, string value) {
            obj.SetValue(DataSortAtTopProperty, value);
        }

        private static void RefreshDefaultSorting(ListView pListView) {
            string _defaultSortingStr = GetDataDetails(pListView, EnumSortType.DEFAULT_SORT);
            UcPagerView _pager = GetPagerObj(pListView);

            if (!string.IsNullOrEmpty(_defaultSortingStr)) {
                if (_pager != null) {
                    UcPagerViewModel _pagerVM = _pager.DataContext as UcPagerViewModel;

                    if (_pagerVM != null) {
                        _pagerVM.InitSortParam(_defaultSortingStr, false);
                    }

                    pListView.Items.SortDescriptions.Clear();
                } else {
                    List<string> _defaultFieldList = _defaultSortingStr.Split('|').Where(w => !string.IsNullOrEmpty(w)).ToList();

                    if (pListView.Items != null && pListView.Items.SortDescriptions != null) {
                        pListView.Items.SortDescriptions.Clear();

                        foreach (string _f in _defaultFieldList) {
                            ListSortDirection _direction = _f.Contains("_DESC") ? ListSortDirection.Descending : ListSortDirection.Ascending;
                            string _field = _f.Replace("_DESC", "");

                            pListView.Items.SortDescriptions.Add(new SortDescription(_field, _direction));
                        }
                    }
                }
            }

            //foreach (GridViewColumn _c in ((GridView)pListView.View).Columns) {
            //    foreach (string _s in _defaultFieldList) {
            //        if (_c.DisplayMemberBinding.BindingGroupName == _s) {
            //            _c.Header += "▲";
            //        }
            //        else if (_c.DisplayMemberBinding.BindingGroupName + "_DESC" == _s) {
            //            _c.Header += "▼";
            //        }
            //    }
            //}
        }

        private static void ColumnHeader_Click(object sender, RoutedEventArgs e) {
            GridViewColumnHeader _headerClicked = e.OriginalSource as GridViewColumnHeader;

            if (_headerClicked != null) {
                string _propertyName = GetPropertyName(_headerClicked.Column);

                if (string.IsNullOrEmpty(_propertyName)) {
                    ListView _lv = sender as ListView;
                    if (_lv == null)
                        return;

                    List<GridViewHeaderRowPresenter> _gvhrpList = _lv.GetVisualDescendants<GridViewHeaderRowPresenter>().ToList();

                    if (_gvhrpList == null || _gvhrpList.Count() == 0)
                        return;

                    int _colIdx = _gvhrpList[0].Columns.IndexOf(_headerClicked.Column);

                    if (_colIdx < 0)
                        return;

                    List<GridViewRowPresenter> _gvrpList = (sender as ListView).GetVisualDescendants<GridViewRowPresenter>().ToList();

                    if (_gvrpList == null || _gvrpList.Count() == 0)
                        return;

                    foreach (GridViewRowPresenter _gvrp in _gvrpList) {
                        DependencyObject _do = VisualTreeHelper.GetChild(_gvrp, _colIdx);
                        if (_do == null)
                            return;

                        List<TextBlock> _tbList = Utils.FindVisualChildren<TextBlock>(_do).ToList();

                        if (_tbList != null && _tbList.Where(w => w.Text != null).Count() > 0) {
                            int _idx = _tbList.IndexOf(_tbList.Where(w => !string.IsNullOrEmpty(w.Text)).FirstOrDefault());

                            if (_idx >= 0) {
                                if (_tbList[_idx].GetBindingExpression(TextBlock.TextProperty) != null)
                                    _propertyName = _tbList[_idx].GetBindingExpression(TextBlock.TextProperty).ResolvedSourcePropertyName;
                            }
                        }

                        if (string.IsNullOrEmpty(_propertyName)) {
                            List<Button> _bList = Utils.FindVisualChildren<Button>(_do).ToList();

                            if (_bList != null && _bList.Where(w => w.Content != null).Count() > 0) {
                                int _idx = _bList.IndexOf(_bList.Where(w => w.Content != null).FirstOrDefault());

                                if (_idx >= 0) {
                                    if (_bList[_idx].GetBindingExpression(Button.ContentProperty) != null)
                                        _propertyName = _bList[_idx].GetBindingExpression(Button.ContentProperty).ResolvedSourcePropertyName;
                                }
                            }
                        }

                        if (!string.IsNullOrEmpty(_propertyName)) {
                            break;
                        }
                    }
                }

                if (!string.IsNullOrEmpty(_propertyName)) {
                    ListView _listView = GetAncestor<ListView>(_headerClicked);
                    if (_listView != null) {
                        ICommand command = GetCommand(_listView);
                        if (command != null) {
                            if (command.CanExecute(_propertyName)) {
                                command.Execute(_propertyName);
                            }
                        } else if (GetDataSort(_listView)) {
                            bool _isAcending = true;
                            List<string> _orderList = new List<string>();
                            string _falgAtTop = GetDataSortAtTop(_listView);

                            if (ApplySort(_listView, _propertyName, ref _isAcending, ref _orderList, _falgAtTop)) {
                                if (_headerClicked.Column.Header as string != null) {
                                    //sort 1
                                    foreach (GridViewColumn _c in ((GridView)_listView.View).Columns) {
                                        if (_c.Header as string != null && (_c.Header.ToString().Contains("▼") || _c.Header.ToString().Contains("▲"))) {
                                            string _oriStr = _c.Header.ToString();

                                            if (_oriStr.Contains("▼"))
                                                _c.Header = _oriStr.Substring(0, _oriStr.IndexOf("▼"));
                                            else if (_oriStr.Contains("▲"))
                                                _c.Header = _oriStr.Substring(0, _oriStr.IndexOf("▲"));
                                        }
                                    }

                                    //sort Multi
                                    //string _oriStr = _headerClicked.Column.Header.ToString();
                                    //if (_oriStr.Contains("▼"))
                                    //    _headerClicked.Column.Header = _oriStr.Substring(0, _oriStr.IndexOf("▼"));
                                    //else if (_oriStr.Contains("▲"))
                                    //    _headerClicked.Column.Header = _oriStr.Substring(0, _oriStr.IndexOf("▲"));

                                    _headerClicked.Column.Header = _headerClicked.Column.Header.ToString() + (_isAcending ? "▲" : "▼");
                                }

                                //sort Multi
                                //Refresh sort number
                                //foreach (GridViewColumn _c in ((GridView)_listView.View).Columns) {
                                //    if (_c.Header as string != null && (_c.Header.ToString().Contains("▼") || _c.Header.ToString().Contains("▲"))) {
                                //        string _fieldName = GetPropertyName(_c);
                                //        bool _isPagerSort = GetPagerObj(_listView) as UcPagerView != null;

                                //        string _oriStr = _c.Header.ToString();

                                //        if (_oriStr.Contains("▼"))
                                //            _c.Header = _oriStr.Substring(0, _oriStr.IndexOf("▼") + 1);
                                //        else if (_oriStr.Contains("▲"))
                                //            _c.Header = _oriStr.Substring(0, _oriStr.IndexOf("▲") + 1);

                                //        _fieldName = _orderList.Where(w => w == _fieldName || w == _fieldName + "_DESC").FirstOrDefault();

                                //        if (!string.IsNullOrEmpty(_fieldName)) {
                                //            if (_orderList.IndexOf(_fieldName) > 0) //sort 1
                                //                _c.Header = _c.Header.ToString() + (_orderList.IndexOf(_fieldName) + 1);
                                //        }
                                //    }
                                //}
                            }
                        }
                    }
                }
            }
        }

        public static T GetAncestor<T>(DependencyObject reference) where T : DependencyObject {
            DependencyObject parent = VisualTreeHelper.GetParent(reference);
            while (!(parent is T)) {
                parent = VisualTreeHelper.GetParent(parent);
            }
            if (parent != null)
                return (T)parent;
            else
                return null;
        }

        public static bool ApplySort(ListView pListView, string pFieldName, ref bool pIsAcending, ref List<string> pOrderList, string pFlagAtTop = "") {
            if (string.IsNullOrEmpty(pFieldName))
                return false;

            if (string.IsNullOrEmpty(GetDataDetails(pListView, EnumSortType.AVAILABLE_SORT)) || GetDataDetails(pListView, EnumSortType.AVAILABLE_SORT).Replace("_DESC", "").Contains("|" + pFieldName + "|")) {
                UcPagerView _pager = GetPagerObj(pListView);

                if (_pager != null) {
                    UcPagerViewModel _pagerVM = _pager.DataContext as UcPagerViewModel;

                    if (_pagerVM != null) {
                        _pagerVM.ApplySortField(pFieldName, ref pIsAcending);
                        string _defaultSortingStr = GetDataDetails(pListView, EnumSortType.DEFAULT_SORT) ?? "";
                        pOrderList = _defaultSortingStr.Split('|').Where(w => !string.IsNullOrEmpty(w)).ToList();//_pagerVM.SortParamList;
                    }
                } else {
                    ListSortDirection _direction = ListSortDirection.Ascending;

                    if (pListView.Items.SortDescriptions.Count > 0) {
                        List<SortDescription> _currentSortList = pListView.Items.SortDescriptions.Where(w => w.PropertyName == pFieldName).ToList();

                        if (_currentSortList.Any()) {
                            if (_currentSortList.FirstOrDefault().PropertyName == pFieldName) {
                                if (_currentSortList.FirstOrDefault().Direction == ListSortDirection.Ascending)
                                    _direction = ListSortDirection.Descending;
                                else
                                    _direction = ListSortDirection.Ascending;
                            }
                        }

                        //sort 1
                        pListView.Items.SortDescriptions.Clear();

                        //sort Multi
                        //foreach (SortDescription _sd in _currentSortList)
                        //    pListView.Items.SortDescriptions.Remove(_sd);
                    }

                    if (!string.IsNullOrEmpty(pFieldName)) {
                        pListView.Items.SortDescriptions.Insert(0, new SortDescription(pFieldName, _direction));
                        //Keep the first row on the top
                        if (!string.IsNullOrEmpty(pFlagAtTop)) {
                            pListView.Items.SortDescriptions.Insert(0, new SortDescription(pFlagAtTop, ListSortDirection.Ascending));
                        }
                    }

                    pOrderList = pListView.Items.SortDescriptions.Select(s => s.PropertyName).ToList();

                    pIsAcending = _direction == ListSortDirection.Ascending;
                }
                return true;
            } else
                return false;
        }

        private static void OnCustomQueryColumnSortChanged(DependencyObject d, DependencyPropertyChangedEventArgs e) {
            string _headerName = e.NewValue as string;

            if (_headerName != "" && _headerName != null) {
                ListView _listView = d as ListView;
                if (_listView != null && _listView.View != null) {
                    foreach (GridViewColumn _c in ((GridView)_listView.View).Columns) {
                        if (_c.Header as string != null && (_c.Header.ToString().Contains("▼") || _c.Header.ToString().Contains("▲"))) {
                            string _oriStr = _c.Header.ToString();

                            if (_oriStr.Contains("▼"))
                                _c.Header = _oriStr.Substring(0, _oriStr.IndexOf("▼"));
                            else if (_oriStr.Contains("▲"))
                                _c.Header = _oriStr.Substring(0, _oriStr.IndexOf("▲"));
                        }

                        if (_c.Header as string != null && _c.Header as string == _headerName) {
                            _c.Header += GetCustomQueryColumnSortAcsc(d) ? "▲" : "▼";
                        }
                    }
                }
            }
        }
    }
}