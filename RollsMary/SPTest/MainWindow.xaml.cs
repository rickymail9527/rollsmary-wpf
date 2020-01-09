using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using SPTest.Helper;
using SPTest.Models;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;
using System.Windows.Threading;
using System.Xml;
using System.Xml.Linq;

namespace SPTest {

    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class MainWindow : Window {
        private static string GETCASEQUERY = "SELECT DISTINCT wCaseName FROM dbo.eCustomTestCase ORDER BY wCaseName";
        private static string GETLISTQUERY = "SELECT DISTINCT wListName FROM dbo.eCustomTestList ORDER BY wListName";
        private static string GETCURRENTTABLEQUERY = "SELECT DISTINCT t.TABLE_SCHEMA+'.'+t.TABLE_NAME AS [name] FROM INFORMATION_SCHEMA.TABLES t WHERE t.TABLE_NAME LIKE 'eCurrentDBResult%' ORDER BY t.TABLE_SCHEMA+'.'+t.TABLE_NAME";
        private static string GETNEWTABLEQUERY = "SELECT DISTINCT t.TABLE_SCHEMA+'.'+t.TABLE_NAME AS [name] FROM INFORMATION_SCHEMA.TABLES t WHERE t.TABLE_NAME LIKE 'eNewDBResult%' ORDER BY t.TABLE_SCHEMA+'.'+t.TABLE_NAME";
        private static string GETTABLEQUERY = "SELECT DISTINCT t.TABLE_SCHEMA+'.'+t.TABLE_NAME AS [name] FROM INFORMATION_SCHEMA.TABLES t WHERE t.TABLE_NAME LIKE 'eNewDBResult%' OR t.TABLE_NAME LIKE 'eCurrentDBResult%' ORDER BY t.TABLE_SCHEMA+'.'+t.TABLE_NAME";

        private List<GetCustomTestListModel> __customTestListToBeDeleted;
        private bool __isSelectedAllCase;
        private bool __isSelectedAllTable;
        private bool __isSelectedBothDB;
        private SqlConnection con = new SqlConnection(ConfigurationManager.ConnectionStrings["WcfLog"].ConnectionString);
        private string DateTimeStr;
        private int LoopCount = 0;
        private int rowNo = 1;
        private int SPCount = 0;

        public bool IsSelectedAllCase {
            get { return __isSelectedAllCase; }
            set {
                __isSelectedAllCase = value;
                CustomTestListInCase.ItemsSource = CustomTestListInCase.ItemsSource.Cast<GetCustomTestListModel>().Select(q => { q.wIsSelected = __isSelectedAllCase; return q; }).ToList();
            }
        }

        public bool IsSelectedAllTable {
            get { return __isSelectedAllTable; }
            set {
                __isSelectedAllTable = value;
                CompareTableResult.ItemsSource = CompareTableResult.ItemsSource.Cast<CompareTestModel>().Select(q => { q.wIsSelected = __isSelectedAllTable; return q; }).ToList();
            }
        }

        public bool IsSelectedBothDB {
            get { return __isSelectedBothDB; }
            set {
                __isSelectedBothDB = value;
                db2_border.Visibility = __isSelectedBothDB ? Visibility.Visible : Visibility.Collapsed;
            }
        }

        public ObservableCollection<GetUnitTestModel> UpdateData;
        public Dictionary<string, ObservableCollection<GetUnitTestModel>> UpdateDataDict;

        public MainWindow() {
            string _dateValue = DateTime.UtcNow.AddHours(8).ToString("yyyyMMddhhmm");
            InitializeComponent();
            //(CompareTableResult.Items.SortDescriptions as INotifyCollectionChanged).CollectionChanged += new NotifyCollectionChangedEventHandler(SortDescriptions_CollectionChanged);
            CustomTestList.ItemsSource = new List<GetCustomTestListModel>();
            UpdateDataDict = new Dictionary<string, ObservableCollection<GetUnitTestModel>>();
            __customTestListToBeDeleted = new List<GetCustomTestListModel>();

            list_name.ItemsSource = GetList(GETLISTQUERY);
            list_name.Text = "List_" + _dateValue;

            list_name_in_case.ItemsSource = GetList(GETLISTQUERY);
            list_name_in_case.Text = "List_" + _dateValue;

            case_name_in_case.Text = "eTestCase_" + _dateValue;

            case_name_in_run.ItemsSource = GetList(GETCASEQUERY);
            case_name_in_run.Text = "eTestCase_" + _dateValue;

            table1_in_compare.ItemsSource = GetList(GETCURRENTTABLEQUERY);
            table2_in_compare.ItemsSource = GetList(GETNEWTABLEQUERY);

            table_in_other.ItemsSource = GetList(GETTABLEQUERY);

            log_from.Text = "eRequestLog" + DateTime.UtcNow.AddDays(-11).ToString("yyyyMMdd");
            log_to.Text = "eRequestLog" + DateTime.UtcNow.AddHours(-1).ToString("yyyyMMdd");
            currentConnectionString.Text = ConfigurationManager.ConnectionStrings["WcfLog"].ConnectionString;

            db1_connectionString.Text = ConfigurationManager.ConnectionStrings["WcfLog"].ConnectionString;
            db2_connectionString.Text = ConfigurationManager.ConnectionStrings["WcfLog"].ConnectionString;
        }

        private object AddNewCaseTab(string pTableName, bool pIsOneByOne) {
            string _tag = pTableName.Replace(".", "").Replace(", ", ""); // used for export button and export textboxes
            ListView _itemListView;
            TextBox _exportListTextBox = new TextBox() { Text = "", Width = 150, Name = _tag + "_expl" };
            TextBox _exportCaseTextBox = new TextBox() { Text = "", Width = 150, Name = _tag + "_expc" };
            GridView _gdView = new GridView();
            FrameworkElementFactory _hdrFactory = new FrameworkElementFactory(typeof(StackPanel));
            FrameworkElementFactory _btnFactory = new FrameworkElementFactory(typeof(Button));
            FrameworkElementFactory _hCBFactory = new FrameworkElementFactory(typeof(CheckBox));
            Setter _bgF = new Setter() { Property = ListViewItem.BackgroundProperty, Value = System.Windows.Media.Brushes.LightPink };
            Setter _bgS = new Setter() { Property = ListViewItem.BackgroundProperty, Value = System.Windows.Media.Brushes.LightGreen };
            DataTrigger _trgF = new DataTrigger() { Binding = new Binding("wStatus"), Value = "F" };
            DataTrigger _trgS = new DataTrigger() { Binding = new Binding("wStatus"), Value = "S" };
            Style _style = new Style(typeof(ListViewItem));
            DockPanel _dockPanel = new DockPanel();
            StackPanel _innerSPanel = new StackPanel() { Orientation = Orientation.Horizontal };
            TabItem _item;

            if (!pIsOneByOne) {
                _hdrFactory.SetValue(StackPanel.OrientationProperty, Orientation.Horizontal);

                _btnFactory.SetValue(Button.ContentProperty, "Export");
                _btnFactory.SetValue(Button.MarginProperty, new Thickness(5, 0, 0, 0));
                _btnFactory.SetValue(Button.TagProperty, _tag);
                _btnFactory.SetValue(Button.CommandParameterProperty, new Binding() { RelativeSource = new RelativeSource(RelativeSourceMode.FindAncestor, typeof(ListView), 1) });
                _btnFactory.AddHandler(Button.ClickEvent, new RoutedEventHandler(Export_In_Run_Click));

                _hCBFactory.SetValue(CheckBox.CommandParameterProperty, new Binding() { RelativeSource = new RelativeSource(RelativeSourceMode.FindAncestor, typeof(ListView), 1) });
                _hCBFactory.SetValue(CheckBox.VerticalAlignmentProperty, VerticalAlignment.Center);
                _hCBFactory.SetValue(CheckBox.HorizontalAlignmentProperty, HorizontalAlignment.Center);
                _hCBFactory.AddHandler(CheckBox.CheckedEvent, new RoutedEventHandler(Check_All_In_Run_Click));
                _hCBFactory.AddHandler(CheckBox.UncheckedEvent, new RoutedEventHandler(Check_All_In_Run_Click));

                _hdrFactory.AppendChild(_hCBFactory);
                _hdrFactory.AppendChild(_btnFactory);

                _gdView.Columns.Add(new GridViewColumn() {
                    CellTemplate = new DataTemplate() { VisualTree = new FrameworkElementFactory(typeof(CheckBox)) },
                    HeaderTemplate = new DataTemplate() { VisualTree = _hdrFactory }
                });
                _gdView.Columns.Add(new GridViewColumn() { Width = 50, DisplayMemberBinding = new Binding("RowID"), Header = "RowID" });
                _gdView.Columns.Add(new GridViewColumn() { Width = 50, DisplayMemberBinding = new Binding("wRowNo"), Header = "RowNo." });
                _gdView.Columns.Add(new GridViewColumn() { Width = 150, DisplayMemberBinding = new Binding("wDBName"), Header = "DBName" });
                _gdView.Columns.Add(new GridViewColumn() { Width = 400, DisplayMemberBinding = new Binding("wConnectionString"), Header = "wConnectionString" });
                _gdView.Columns.Add(new GridViewColumn() { Width = 250, DisplayMemberBinding = new Binding("wSPName"), Header = "wSPName" });
                _gdView.Columns.Add(new GridViewColumn() { Width = 150, DisplayMemberBinding = new Binding("wStartTime"), Header = "wStartTime" });
                _gdView.Columns.Add(new GridViewColumn() { Width = 150, DisplayMemberBinding = new Binding("wEndTime"), Header = "wEndTime" });
                _gdView.Columns.Add(new GridViewColumn() { Width = 150, DisplayMemberBinding = new Binding("wSpentTimeDisplay"), Header = "wtimespentdiff" });
                _gdView.Columns.Add(new GridViewColumn() { Width = 50, DisplayMemberBinding = new Binding("wStatus"), Header = "wStatus" });
                _gdView.Columns.Add(new GridViewColumn() { Width = 400, DisplayMemberBinding = new Binding("wRemark"), Header = "wRemark" });

                _trgF.Setters.Add(_bgF);
                _trgS.Setters.Add(_bgS);
                _style.Triggers.Add(_trgF);
                _style.Triggers.Add(_trgS);

                _itemListView = new ListView() {
                    View = _gdView,
                    Margin = new Thickness(0, 5, 0, 0),
                    ItemsSource = UpdateDataDict[pTableName],
                    ItemContainerStyle = _style
                };

                _innerSPanel.Children.Add(new TextBlock() { Text = "Export List As ", Margin = new Thickness(5, 0, 0, 0), Width = 100 });
                _innerSPanel.Children.Add(_exportListTextBox);

                _innerSPanel.Children.Add(new TextBlock() { Text = "Export Case As ", Margin = new Thickness(5, 0, 0, 0), Width = 100 });
                _innerSPanel.Children.Add(_exportCaseTextBox);

                _innerSPanel.SetValue(DockPanel.DockProperty, Dock.Top);
                _itemListView.SetValue(DockPanel.DockProperty, Dock.Top);

                _dockPanel.Children.Add(_innerSPanel);
                _dockPanel.Children.Add(_itemListView);

                _item = new TabItem() {
                    Content = _dockPanel,
                    Header = pTableName
                };

                tab_control_run.Items.Add(_item);
                tab_control_run.SelectedItem = _item;
                _item.Focus();

                this.RegisterName(_tag + "_expl", _exportListTextBox);
                this.RegisterName(_tag + "_expc", _exportCaseTextBox);
                return _itemListView;
            }
            return null;
        }

        private void Check_All_In_Run_Click(object sender, RoutedEventArgs e) {
            CheckBox _checkbox = sender as CheckBox;
            ListView _listView = _checkbox.CommandParameter as ListView;

            List<GridViewRowPresenter> _gvrpList = _listView.GetVisualDescendants<GridViewRowPresenter>().ToList();

            if (_gvrpList == null || _gvrpList.Count() == 0)
                return;

            foreach (GridViewRowPresenter _gvrp in _gvrpList) {
                DependencyObject _do = System.Windows.Media.VisualTreeHelper.GetChild(_gvrp, 0);
                if (_do == null)
                    return;

                List<CheckBox> _bList = Utils.FindVisualChildren<CheckBox>(_do).ToList();
                _bList.Select(q => { q.IsChecked = _checkbox.IsChecked; return q; }).ToList();
            }
        }

        private void Clear_Click(object sender, RoutedEventArgs e) {
            CustomTestList.ItemsSource = new List<GetCustomTestListModel>();
        }

        private void Compare_Table_Click(object sender, RoutedEventArgs e) {
            if (string.IsNullOrEmpty(table1_in_compare.Text)) {
                MessageBox.Show("Please input Table 1 ");
                return;
            }

            if (string.IsNullOrEmpty(table2_in_compare.Text)) {
                MessageBox.Show("Please input Table 2 ");
                return;
            }

            if (tsd_symbol.SelectionBoxItem.ToString() != "" &&
                tsd_symbol.SelectionBoxItem.ToString() != "<=" &&
                tsd_symbol.SelectionBoxItem.ToString() != "<" &&
                tsd_symbol.SelectionBoxItem.ToString() != "=" &&
                tsd_symbol.SelectionBoxItem.ToString() != ">" &&
                tsd_symbol.SelectionBoxItem.ToString() != ">=") {
                MessageBox.Show("Please input correct Time Spent Diff symbol.");
                return;
            }

            int _timeSpentDiffValue;
            if (!int.TryParse(tsd_value.Text, out _timeSpentDiffValue)) {
                MessageBox.Show("Please input correct Time Spent Diff value.");
                return;
            }

            if (same_response.SelectionBoxItem.ToString() != "" &&
                same_response.SelectionBoxItem.ToString() != "Y" &&
                same_response.SelectionBoxItem.ToString() != "N") {
                MessageBox.Show("Please input correct Same Response value.");
                return;
            }

            CompareTableResult.ItemsSource = CompareTest(table1_in_compare.Text, table2_in_compare.Text, sp_name_in_compare.Text, tsd_symbol.SelectionBoxItem.ToString(), _timeSpentDiffValue, same_response.SelectionBoxItem.ToString());
        }

        private void Compare_Table_Sorting(object sender, DataGridSortingEventArgs e) {
            DataGrid dataGrid = sender as DataGrid;

            string sortPropertyName = Utils.GetSortMemberPath(e.Column);
            if (!string.IsNullOrEmpty(sortPropertyName)) {
                // sorting is cleared when the previous state is Descending
                if (e.Column.SortDirection.HasValue && e.Column.SortDirection.Value == ListSortDirection.Descending) {
                    int index = Utils.FindSortDescription(dataGrid.Items.SortDescriptions, sortPropertyName);
                    if (index != -1) {
                        e.Column.SortDirection = null;

                        // remove the sort description
                        dataGrid.Items.SortDescriptions.RemoveAt(index);
                        dataGrid.Items.Refresh();

                        if ((Keyboard.Modifiers & ModifierKeys.Shift) != ModifierKeys.Shift) {
                            // clear any other sort descriptions for the multisorting case
                            dataGrid.Items.SortDescriptions.Clear();
                            dataGrid.Items.Refresh();
                        }

                        // stop the default sort
                        e.Handled = true;
                    }
                }
            }
        }

        private List<CompareTestModel> CompareTest(string pTable1, string pTable2, string pSPName, string pTimeSpentDiffSymbol, int pTimeSpentDiffValue, string pSameResponse) {
            List<CompareTestModel> _rtn = new List<CompareTestModel>();

            try {
                con.Open();
                using (SqlCommand cmd = new SqlCommand("dbo.CompareTestResult", con)) {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@pNewResultTable", pTable2);
                    cmd.Parameters.AddWithValue("@pCurrentResultTable", pTable1);
                    cmd.Parameters.AddWithValue("@pSPName", pSPName);
                    cmd.Parameters.AddWithValue("@pTimeSpentDiffSymbol", pTimeSpentDiffSymbol);
                    cmd.Parameters.AddWithValue("@pTimeSpentDiffValue", pTimeSpentDiffValue);
                    cmd.Parameters.AddWithValue("@pSameResponse", pSameResponse);
                    cmd.Parameters.AddWithValue("@pWithNoParams", string.Empty);

                    var reader = cmd.ExecuteReader();

                    while (reader.Read()) {
                        var _m = new CompareTestModel();

                        _m.RowID = reader.IsDBNull(0) ? 0 : reader.GetFieldValue<long>(0);
                        _m.wTestRID = reader.IsDBNull(1) ? 0 : reader.GetFieldValue<long>(1);
                        _m.wParamRID = reader.IsDBNull(2) ? 0 : reader.GetFieldValue<long>(2);
                        _m.wVersion = reader.IsDBNull(3) ? null : reader.GetFieldValue<string>(3);
                        _m.wCurrentDBName = reader.IsDBNull(4) ? null : reader.GetFieldValue<string>(4);
                        _m.wNewDBName = reader.IsDBNull(5) ? null : reader.GetFieldValue<string>(5);
                        _m.wSPName = reader.IsDBNull(6) ? null : reader.GetFieldValue<string>(6);
                        _m.wCurrentSpentTime = reader.IsDBNull(7) ? new TimeSpan() : reader.GetFieldValue<TimeSpan>(7);
                        _m.wNewSpentTime = reader.IsDBNull(8) ? new TimeSpan() : reader.GetFieldValue<TimeSpan>(8);
                        _m.wTimeSpentDiff = reader.IsDBNull(9) ? 0 : reader.GetFieldValue<int>(9);
                        _m.wTimeSpentDiffPercent = reader.IsDBNull(10) ? 0 : reader.GetFieldValue<double>(10);
                        _m.wSameResponse = reader.IsDBNull(11) ? null : reader.GetFieldValue<string>(11);
                        _m.wCurrentStatus = reader.IsDBNull(12) ? ' ' : reader.GetFieldValue<string>(12)[0];
                        _m.wNewStatus = reader.IsDBNull(13) ? ' ' : reader.GetFieldValue<string>(13)[0];
                        _m.wCurrentResponse = reader.IsDBNull(14) ? null : reader.GetFieldValue<string>(14);
                        _m.wNewResponse = reader.IsDBNull(15) ? null : reader.GetFieldValue<string>(15);
                        _m.wCurrentParams = reader.IsDBNull(16) ? null : reader.GetFieldValue<string>(16);
                        _m.wNewParams = reader.IsDBNull(17) ? null : reader.GetFieldValue<string>(17);

                        _rtn.Add(_m);
                    }

                    reader.Close();
                }
                con.Close();
            } catch (Exception _ex) {
                MessageBox.Show("CompareTest Error : " + _ex);
            }

            return _rtn;
        }

        private void Delete_List_Click(object sender, KeyEventArgs e) {
            if (e.Key == Key.Delete) {
                var _grid = sender as DataGrid;
                if (_grid.SelectedItems != null && _grid.SelectedItems.Count > 0) {
                    __customTestListToBeDeleted.AddRange(_grid.SelectedItems.OfType<GetCustomTestListModel>().Where(q => q.RowID != null).ToList());
                    __customTestListToBeDeleted.Select(q => { q.RecordState = 'D'; return q; }).ToList();
                }
            }
        }

        private void Drop_Table_Click(object sender, RoutedEventArgs e) {
            MessageBoxResult _isDropped = MessageBoxResult.No;

            if (string.IsNullOrEmpty(table_in_other.Text)) {
                MessageBox.Show("Please input Table in Tab Other. ");
                return;
            }

            _isDropped = MessageBox.Show("Confirm Drop?", "Save", MessageBoxButton.YesNo);

            if (_isDropped == MessageBoxResult.Yes) {
                if (DropTable(table_in_other.Text)) {
                    MessageBox.Show("Table " + table_in_other.Text + " Dropped.");
                    table_in_other.ItemsSource = GetList(GETTABLEQUERY);
                    table_in_other.Text = string.Empty;
                }
            }
        }

        private bool DropTable(string pTable) {
            string _queryString = "DROP TABLE " + pTable;
            try {
                con.Open();
                using (SqlCommand cmd = new SqlCommand(_queryString, con)) {
                    cmd.ExecuteNonQuery();
                }
                con.Close();
            } catch (Exception _ex) {
                MessageBox.Show("DropTable Error :" + _ex);
                return false;
            }
            return true;
        }

        private void Export_In_Compare_Click(object sender, RoutedEventArgs e) {
            XElement _selectedRowID;
            List<GetCustomTestCaseModel> _customTestCase;
            List<SetCustomTestCaseModel> _setCustomTestCase = new List<SetCustomTestCaseModel>();
            List<GetCustomTestListModel> _setCustomTestList = new List<GetCustomTestListModel>();

            if (CompareTableResult.ItemsSource == null || CompareTableResult.ItemsSource.Cast<CompareTestModel>().Count() == 0)
                return;

            if (string.IsNullOrEmpty(compare_expl.Text)) {
                MessageBox.Show("Please input Export List As in Tab Compare");
                return;
            }

            if (string.IsNullOrEmpty(compare_expc.Text)) {
                MessageBox.Show("Please input Export Case As in Tab Compare");
                return;
            }

            List<CompareTestModel> _itemToExport = CompareTableResult.ItemsSource.Cast<CompareTestModel>().Where(q => q.wIsSelected).ToList();

            if (_itemToExport == null || _itemToExport.Count() == 0) {
                MessageBox.Show("Please select at least one row to export.");
                return;
            }

            // Export Here
            _selectedRowID = new XElement("DataSet", _itemToExport.Select(q => new XElement("Record", new XAttribute("RowID", q.RowID.ToString()))));

            _customTestCase = GetCustomTestCase(string.Empty, _selectedRowID.ToString());

            if (_customTestCase != null && _customTestCase.Count() > 0) {
                _setCustomTestList.AddRange(
                    _customTestCase.GroupBy(q => new { q.wOperateName, q.wSPName, q.wNewSPName })
                    .Select(q => new GetCustomTestListModel() {
                        RowID = 0,
                        wListName = compare_expl.Text,
                        wOperateName = q.First().wOperateName,
                        wSPName = q.First().wSPName,
                        wNewSPName = q.First().wNewSPName,
                        RecordState = 'I'
                    }));

                if (_setCustomTestList != null && _setCustomTestList.Count() > 0) {
                    SetCustomTestList(_setCustomTestList);

                    _setCustomTestList = GetCustomTestList(compare_expl.Text);

                    _setCustomTestCase.AddRange(
                                        from item1 in _customTestCase
                                        join item2 in _setCustomTestList
                                        on new { item1.wOperateName, item1.wSPName, item1.wNewSPName } equals new { item2.wOperateName, item2.wSPName, item2.wNewSPName }
                                        select new SetCustomTestCaseModel() { RowID = 0, wRefRID = item2.RowID, wCaseName = compare_expc.Text, wParams = item1.wParams, RecordState = 'I' });

                    if (_setCustomTestCase != null && _setCustomTestCase.Count() > 0) {
                        SetCustomTestCase(_setCustomTestCase, string.Empty, string.Empty, 0);
                    }

                    MessageBox.Show("Successful Export");
                }
            }
        }

        private void Export_In_Run_Click(object sender, RoutedEventArgs e) {
            Button _btn = sender as Button;
            ListView _listView = _btn.CommandParameter as ListView;
            List<GetUnitTestModel> _itemToExport = new List<GetUnitTestModel>();
            List<GridViewRowPresenter> _gvrpList;
            List<GetCustomTestCaseModel> _customTestCase;
            List<SetCustomTestCaseModel> _setCustomTestCase = new List<SetCustomTestCaseModel>();
            List<GetCustomTestListModel> _setCustomTestList = new List<GetCustomTestListModel>();

            var _exportList = this.FindName(_btn.Tag.ToString() + "_expl");
            var _exportCase = this.FindName(_btn.Tag.ToString() + "_expc");

            if (_exportList != null && _exportCase != null && _exportList is TextBox && _exportCase is TextBox) {
                TextBox _tblist = _exportList as TextBox;
                TextBox _tbCase = _exportCase as TextBox;

                if (string.IsNullOrEmpty(_tblist.Text)) {
                    MessageBox.Show("Please input Export List As in Tab Run");
                    return;
                }

                if (string.IsNullOrEmpty(_tbCase.Text)) {
                    MessageBox.Show("Please input Export Case As in Tab Run");
                    return;
                }

                _gvrpList = _listView.GetVisualDescendants<GridViewRowPresenter>().ToList();

                if (_gvrpList == null || _gvrpList.Count() == 0)
                    return;

                foreach (GridViewRowPresenter _gvrp in _gvrpList) {
                    DependencyObject _do = System.Windows.Media.VisualTreeHelper.GetChild(_gvrp, 0);
                    if (_do == null)
                        return;
                    List<CheckBox> _bList = Utils.FindVisualChildren<CheckBox>(_do).ToList();
                    if (_bList.All(q => q.IsChecked == true)) {
                        _itemToExport.Add(_gvrp.DataContext as GetUnitTestModel);
                    }
                }

                if (_itemToExport == null || _itemToExport.Count == 0) {
                    MessageBox.Show("Please select at least one row to export.");
                    return;
                }

                // Export Here
                _customTestCase = GetCustomTestCase(case_name_in_run.Text);

                if (_customTestCase != null && _customTestCase.Count() > 0) {
                    _setCustomTestList.AddRange(
                        _customTestCase.Where(q => _itemToExport.Select(x => x.RowID).ToList().Contains((long)q.RowID))
                        .GroupBy(q => new { q.wOperateName, q.wSPName, q.wNewSPName })
                        .Select(q => new GetCustomTestListModel() {
                            RowID = 0,
                            wListName = _tblist.Text,
                            wOperateName = q.First().wOperateName,
                            wSPName = q.First().wSPName,
                            wNewSPName = q.First().wNewSPName,
                            RecordState = 'I'
                        }));

                    if (_setCustomTestList != null && _setCustomTestList.Count() > 0) {
                        SetCustomTestList(_setCustomTestList);

                        _setCustomTestList = GetCustomTestList(_tblist.Text);

                        _setCustomTestCase.AddRange(
                                            from item1 in _customTestCase.Where(q => _itemToExport.Select(x => x.RowID).ToList().Contains((long)q.RowID))
                                            join item2 in _setCustomTestList
                                            on new { item1.wOperateName, item1.wSPName, item1.wNewSPName } equals new { item2.wOperateName, item2.wSPName, item2.wNewSPName }
                                            select new SetCustomTestCaseModel() { RowID = 0, wRefRID = item2.RowID, wCaseName = _tbCase.Text, wParams = item1.wParams, RecordState = 'I' });

                        if (_setCustomTestCase != null && _setCustomTestCase.Count() > 0) {
                            SetCustomTestCase(_setCustomTestCase, string.Empty, string.Empty, 0);
                        }

                        MessageBox.Show("Successful Export");
                    }
                }
            }
        }

        private List<GetCustomTestCaseModel> GetCustomTestCase(string pCaseName, string pRowIDXML = "<DataSet/>") {
            List<GetCustomTestCaseModel> _rtn = new List<GetCustomTestCaseModel>();

            try {
                con.Open();
                using (SqlCommand cmd = new SqlCommand("dbo.GetCustomTestCase", con)) {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@pCaseName", pCaseName);
                    cmd.Parameters.AddWithValue("pRowIDXML", pRowIDXML);

                    var reader = cmd.ExecuteReader();

                    while (reader.Read()) {
                        var _m = new GetCustomTestCaseModel();

                        _m.RowID = reader.IsDBNull(0) ? 0 : reader.GetFieldValue<long>(0);
                        _m.wRefRID = reader.IsDBNull(1) ? 0 : reader.GetFieldValue<long>(1);
                        _m.wCaseName = reader.IsDBNull(2) ? null : reader.GetFieldValue<string>(2);
                        _m.wParams = reader.IsDBNull(3) ? null : reader.GetFieldValue<string>(3);
                        _m.wListName = reader.IsDBNull(4) ? null : reader.GetFieldValue<string>(4);
                        _m.wOperateName = reader.IsDBNull(5) ? null : reader.GetFieldValue<string>(5);
                        _m.wSPName = reader.IsDBNull(6) ? null : reader.GetFieldValue<string>(6);
                        _m.wNewSPName = reader.IsDBNull(7) ? null : reader.GetFieldValue<string>(7);

                        _rtn.Add(_m);
                    }

                    reader.Close();
                }
                con.Close();
            } catch (Exception _ex) {
                MessageBox.Show("GetCustomTestCase Error, " + _ex);
            }

            return _rtn;
        }

        private List<GetCustomTestListModel> GetCustomTestList(string pListName) {
            List<GetCustomTestListModel> _rtn = new List<GetCustomTestListModel>();

            try {
                con.Open();
                using (SqlCommand cmd = new SqlCommand("dbo.GetCustomTestList", con)) {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@pListName", pListName);

                    var reader = cmd.ExecuteReader();

                    while (reader.Read()) {
                        var _m = new GetCustomTestListModel();

                        _m.RowID = reader.IsDBNull(0) ? 0 : reader.GetFieldValue<long>(0);
                        _m.wListName = reader.IsDBNull(1) ? null : reader.GetFieldValue<string>(1);
                        _m.wOperateName = reader.IsDBNull(2) ? null : reader.GetFieldValue<string>(2);
                        _m.wSPName = reader.IsDBNull(3) ? null : reader.GetFieldValue<string>(3);
                        _m.wNewSPName = reader.IsDBNull(4) ? null : reader.GetFieldValue<string>(4);

                        _rtn.Add(_m);
                    }

                    reader.Close();
                }
                con.Close();
            } catch (Exception _ex) {
                MessageBox.Show("GetCustomTestList Error, " + _ex);
            }

            return _rtn;
        }

        private List<string> GetList(string pQuery) {
            List<string> _list = new List<string>();

            try {
                con.Open();
                using (SqlCommand cmd = new SqlCommand(pQuery, con)) {
                    using (IDataReader _dr = cmd.ExecuteReader()) {
                        while (_dr.Read()) {
                            if (!_dr.IsDBNull(0)) {
                                _list.Add(_dr.GetString(0));
                            }
                        }

                        _dr.Close();
                    }
                }
                con.Close();
            } catch (Exception _ex) {
                MessageBox.Show("GetList Error, " + _ex + " " + pQuery);
            }

            return _list;
        }

        private void paste_List(object sender, KeyEventArgs e) {
            if (e.Key == Key.V && (Keyboard.Modifiers & ModifierKeys.Control) == ModifierKeys.Control) {
                List<GetCustomTestListModel> newItemSource = CustomTestList.ItemsSource.Cast<GetCustomTestListModel>().ToList();
                int selectedColumnIndex = CustomTestList.CurrentCell.Column.DisplayIndex;
                int selectedRowIndex = CustomTestList.SelectedIndex;
                string bePasteValue = Clipboard.GetData(DataFormats.Text) as string;
                string[] stringSeparators = new string[] { "\r\n" };
                List<string> rows = bePasteValue.Split(stringSeparators, StringSplitOptions.None).ToList();
                int rowCount = 0;
                foreach (string row in rows) {
                    string[] Separators = new string[] { "\t" };
                    List<string> items = row.Split(Separators, StringSplitOptions.None).ToList();
                    GetCustomTestListModel newRow = new GetCustomTestListModel();
                    if (items.Count < 4 && items.Count > 0) {
                        if (items.Count == 3 && selectedColumnIndex == 1) {
                            newRow.wOperateName = items[0];
                            newRow.wSPName = items[1];
                            newRow.wNewSPName = items[2];
                        } else if (items.Count == 2) {
                            switch (selectedColumnIndex) {
                                case 1:
                                    newRow.wOperateName = items[0];
                                    newRow.wSPName = items[1];
                                    break;

                                case 2:
                                    newRow.wSPName = items[0];
                                    newRow.wNewSPName = items[1];
                                    break;
                            }
                        } else if (items.Count == 1) {
                            switch (selectedColumnIndex) {
                                case 1:
                                    newRow.wOperateName = items[0];
                                    break;

                                case 2:
                                    newRow.wSPName = items[0];
                                    break;

                                case 3:
                                    newRow.wNewSPName = items[0];
                                    break;
                            }
                        }
                        if (newItemSource.Count <= selectedRowIndex + rowCount) {
                            newItemSource.Add(newRow);
                        } else {
                            newItemSource[selectedRowIndex + rowCount].wOperateName = newRow.wOperateName ?? newItemSource[selectedRowIndex + rowCount].wOperateName;
                            newItemSource[selectedRowIndex + rowCount].wSPName = newRow.wSPName ?? newItemSource[selectedRowIndex + rowCount].wSPName;
                            newItemSource[selectedRowIndex + rowCount].wNewSPName = newRow.wNewSPName ?? newItemSource[selectedRowIndex + rowCount].wNewSPName;
                        }
                    }
                    rowCount++;
                }
                CustomTestList.ItemsSource = newItemSource;
            }
        }

        private void Reset(string pTableName = "", object pListView = null) {
            if (pListView != null && pListView is ListView) {
                (pListView as ListView).ItemsSource = null;
                (pListView as ListView).ItemsSource = UpdateDataDict[pTableName];
                (pListView as ListView).ScrollIntoView(UpdateDataDict[pTableName].Where(q => string.IsNullOrEmpty(q.wRemark)).FirstOrDefault());
            }
        }

        private void Run(GetUnitTestModel pData, bool pIsCase = false, string pTableName = "", object pListView = null) {
            try {
                pData.wRemark = "Start...";

                if (pData.wParamRID != 0) {
                    try {
                        pData.wParams.Replace("\"\\u0000\"", "null");
                        XmlDocument _doc = Utils.JsonToXML(pData.wParams);
                        string _pXMLStr = _doc.InnerXml;

                        //using (SqlConnection connection = new SqlConnection(ConfigurationManager.ConnectionStrings["WcfLog"].ConnectionString)) {
                        using (SqlConnection connection = new SqlConnection(pData.wConnectionString)) {
                            connection.Open();

                            using (SqlCommand testcase = new SqlCommand("dbo.ExecuteTestCaseXML", connection)) {
                                testcase.CommandTimeout = 180;
                                testcase.CommandType = CommandType.StoredProcedure;

                                testcase.Parameters.AddWithValue("@pDBName", pData.wDBName);
                                testcase.Parameters.AddWithValue("@pSPName", pData.wSPName);
                                testcase.Parameters.AddWithValue("@pParamStr", _pXMLStr);
                                testcase.Parameters.AddWithValue("@pShowStr", "N");

                                //var testcaseReader = testcase.ExecuteReader();

                                pData.wStartTime = DateTime.Now;
                                using (SqlDataAdapter da = new SqlDataAdapter(testcase)) {
                                    DataSet _xmlStr = new DataSet();
                                    da.Fill(_xmlStr);


                                    if (_xmlStr.Tables[0].AsEnumerable().Count() <= 1000) {
                                        pData.wResponse = JsonConvert.SerializeObject(_xmlStr.Tables[0]);
                                    } else {
                                        throw new Exception("Data Too Large");
                                    }
                                }

                                pData.wEndTime = DateTime.Now;

                                pData.wSpentTime = pData.wEndTime - pData.wStartTime;
                                pData.wSpentTimeDisplay = timeSpanInSecond(pData.wSpentTime.Value);
                                pData.wStatus = 'S';
                            }

                            connection.Close();
                        }
                        pData.wRemark = " - Success";
                    } catch (Exception _ex) {
                        pData.wResponse = _ex.Message;
                        pData.wStatus = 'F';
                        pData.wRemark = " - Fail - " + pData.wResponse;
                    }
                } else {
                    pData.wResponse = "No Params";
                    pData.wStatus = 'F';
                    pData.wRemark = " - Fail - No Params";
                }
            } catch (Exception _ex) {
                pData.wStatus = 'F';
                pData.wRemark = "db error: " + _ex.Message;
            } finally {
                System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Send,
                    (ThreadStart)delegate () {
                        LoopCount++;
                        txtLoopCount.Text = LoopCount.ToString() + " / " + SPCount.ToString();
                        Reset(pTableName, pListView);
                    }
                );
            }
        }

        private async void Run_Case_Click(object sender, RoutedEventArgs e) {
            int _savePerRow = 0;
            bool _isBothDB = both_case_db.IsChecked ?? false;
            bool _isDB1NewSP = db1_new_sp.IsChecked ?? false;
            bool _isDB2NewSP = db2_new_sp.IsChecked ?? false;
            string _db1_name = db1_name.Text;
            string _db2_name = db2_name.Text;
            string _tableName = string.Empty;
            List<GetCustomTestCaseModel> _lstTestCase;
            ObservableCollection<GetUnitTestModel> _update_list = new ObservableCollection<GetUnitTestModel>();
            List<GetUnitTestModel> _lstTestCaseToSave = new List<GetUnitTestModel>();

            int _loopCount = 0;

            if (string.IsNullOrEmpty(case_name_in_run.Text) || string.IsNullOrWhiteSpace(case_name_in_run.Text)) {
                MessageBox.Show("Please input Case Name in Tab Run.");
                return;
            }

            if (string.IsNullOrEmpty(save_row.Text) || !int.TryParse(save_row.Text, out _savePerRow)) {
                MessageBox.Show("Please input a valid number in Save Per Row");
                return;
            }

            if (string.IsNullOrEmpty(db2_name.Text) || string.IsNullOrWhiteSpace(db2_name.Text)) {
                MessageBox.Show("Please input New DB.");
                return;
            }

            if (string.IsNullOrEmpty(db1_name.Text) || string.IsNullOrWhiteSpace(db1_name.Text)) {
                MessageBox.Show("Please input Current DB.");
                return;
            }

            if (string.IsNullOrEmpty(db1_connectionString.Text) || string.IsNullOrWhiteSpace(db1_connectionString.Text)) {
                MessageBox.Show("Please input Current DB Connection String.");
                return;
            }

            if (string.IsNullOrEmpty(db2_connectionString.Text) || string.IsNullOrWhiteSpace(db2_connectionString.Text)) {
                MessageBox.Show("Please input New DB Connection String.");
                return;
            }

            run_case.IsEnabled = false;
            run_case_obo.IsEnabled = false;

            DateTimeStr = DateTime.Now.ToString("yyyyMMddHHmmss");
            _lstTestCase = GetCustomTestCase(case_name_in_run.Text);
            _lstTestCase.ForEach(q => {
                _update_list.Add(new GetUnitTestModel() {
                    RowID = q.RowID ?? 0,
                    wTestRID = q.RowID ?? 0,
                    wParamRID = q.RowID ?? 0,
                    wVersion = string.Empty,
                    wDBName = db1_name.Text,
                    wConnectionString = db1_connectionString.Text,
                    wSPName = _isDB1NewSP ? q.wNewSPName : q.wSPName,
                    wParams = q.wParams,
                    wRowNo = _update_list.Count + 1,
                    wStartTime = null,
                    wEndTime = null,
                    wSpentTime = null,
                    wResponse = null,
                    wStatus = null,
                    wRemark = null,
                    task = null,
                    tbl = 'C'
                });
            });
            _tableName = "dbo.eCurrentDBResult_" + DateTimeStr.ToString();

            if (_isBothDB) {
                _lstTestCase.ForEach(q => {
                    _update_list.Add(new GetUnitTestModel() {
                        RowID = q.RowID ?? 0,
                        wTestRID = q.RowID ?? 0,
                        wParamRID = q.RowID ?? 0,
                        wVersion = string.Empty,
                        wDBName = db2_name.Text,
                        wConnectionString = db2_connectionString.Text,
                        wSPName = _isDB2NewSP ? q.wNewSPName : q.wSPName,
                        wParams = q.wParams,
                        wRowNo = _update_list.Count + 1,
                        wStartTime = null,
                        wEndTime = null,
                        wSpentTime = null,
                        wResponse = null,
                        wStatus = null,
                        wRemark = null,
                        task = null,
                        tbl = 'N'
                    });
                });
                _tableName += ", dbo.eNewDBResult_" + DateTimeStr.ToString();
            }

            UpdateDataDict.Add(_tableName, _update_list);

            var _itemListView = AddNewCaseTab(_tableName, false);
            await Task.Delay(1000);

            if (_itemListView != null && _itemListView is ListView && UpdateDataDict[_tableName] != null && UpdateDataDict[_tableName].Count() > 0) {
                LoopCount = 0;
                SPCount = UpdateDataDict[_tableName].Count;
                txtLoopCount.Text = LoopCount.ToString() + " / " + SPCount.ToString();
                await Task.Run(() => {
                    using (SemaphoreSlim concurrencySemaphore = new SemaphoreSlim(_savePerRow)) {
                        foreach (var item in UpdateDataDict[_tableName]) {
                            if (_loopCount >= _savePerRow) {
                                Task.WaitAll(_lstTestCaseToSave.Select(q => q.task).ToArray());
                                SaveDataByCase(_lstTestCaseToSave);
                                _lstTestCaseToSave.Clear();
                                _loopCount = 0;
                            }

                            concurrencySemaphore.Wait();

                            item.task = Task.Factory.StartNew(() => {
                                try {
                                    Run(item, true, _tableName, _itemListView);
                                } finally {
                                    concurrencySemaphore.Release();
                                }
                            });
                            _lstTestCaseToSave.Add(item);
                            _loopCount++;
                        }

                        Task.WaitAll(UpdateDataDict[_tableName].Select(q => q.task).ToArray());
                    }

                    Task.WaitAll(_lstTestCaseToSave.Select(q => q.task).ToArray());
                    SaveDataByCase(_lstTestCaseToSave);
                    _lstTestCaseToSave.Clear();
                    _loopCount = 0;
                });

                if (UpdateDataDict[_tableName].All(q => q.wStatus != null)) {
                    MessageBox.Show("Test Finish");

                    if (_isBothDB) {
                        table1_in_compare.ItemsSource = GetList(GETCURRENTTABLEQUERY);
                        table2_in_compare.ItemsSource = GetList(GETNEWTABLEQUERY);
                        table1_in_compare.Text = "dbo.eCurrentDBResult_" + DateTimeStr.ToString();
                        table2_in_compare.Text = "dbo.eNewDBResult_" + DateTimeStr.ToString();
                        MainTab.SelectedIndex = 3;
                    }
                }
            }

            run_case.IsEnabled = true;
            run_case_obo.IsEnabled = true;
        }

        private async void Run_Case_OBO_Click(object sender, RoutedEventArgs e) {
            int _savePerRow = 0;
            bool _isBothDB = both_case_db.IsChecked ?? false;
            bool _isDB1NewSP = db1_new_sp.IsChecked ?? false;
            bool _isDB2NewSP = db2_new_sp.IsChecked ?? false;
            string _tableName = string.Empty;
            bool _rtn1 = true;
            bool _rtn2 = true;

            if (string.IsNullOrEmpty(case_name_in_run.Text) || string.IsNullOrWhiteSpace(case_name_in_run.Text)) {
                MessageBox.Show("Please input Case Name in Tab Run.");
                return;
            }

            if (string.IsNullOrEmpty(save_row.Text) || !int.TryParse(save_row.Text, out _savePerRow)) {
                MessageBox.Show("Please input a valid number in Save Per Row");
                return;
            }

            if (string.IsNullOrEmpty(db2_name.Text) || string.IsNullOrWhiteSpace(db2_name.Text)) {
                MessageBox.Show("Please input New DB.");
                return;
            }

            if (string.IsNullOrEmpty(db1_name.Text) || string.IsNullOrWhiteSpace(db1_name.Text)) {
                MessageBox.Show("Please input Current DB.");
                return;
            }

            if (string.IsNullOrEmpty(db1_connectionString.Text) || string.IsNullOrWhiteSpace(db1_connectionString.Text)) {
                MessageBox.Show("Please input Current DB connection string.");
                return;
            }

            if (string.IsNullOrEmpty(db2_connectionString.Text) || string.IsNullOrWhiteSpace(db2_connectionString.Text)) {
                MessageBox.Show("Please input New DB connection string.");
                return;
            }

            run_case.IsEnabled = false;
            run_case_obo.IsEnabled = false;

            DateTimeStr = DateTime.Now.ToString("yyyyMMddHHmmss");
            _tableName = "dbo.eCurrentDBResult_" + DateTimeStr.ToString();
            if (_isBothDB) {
                _tableName += ", dbo.eNewDBResult_" + DateTimeStr.ToString();
            }
            UpdateDataDict.Add(_tableName, new ObservableCollection<GetUnitTestModel>());
            var _itemListView = AddNewCaseTab(_tableName, false);
            List<GetCustomTestCaseModel> _lstTestCase_db1 = GetCustomTestCase(case_name_in_run.Text);
            List<GetCustomTestCaseModel> _lstTestCase_db2 = GetCustomTestCase(case_name_in_run.Text);
            SPCount = _lstTestCase_db1.Count;
            if (_isBothDB) {
                SPCount = SPCount + _lstTestCase_db2.Count;
            }
            if (_itemListView != null && _itemListView is ListView) {
                _rtn1 = await Run_OBO(db1_name.Text, _lstTestCase_db1, pConnectionString: db1_connectionString.Text, test_case: case_name_in_run.Text, tbl: 'C', pIsNewSP: _isDB1NewSP, pListView: _itemListView, pTableName: _tableName);

                if (_isBothDB) {
                    _rtn2 = await Run_OBO(db2_name.Text, _lstTestCase_db2, pConnectionString: db2_connectionString.Text, test_case: case_name_in_run.Text, tbl: 'N', pIsNewSP: _isDB2NewSP, pListView: _itemListView, pTableName: _tableName);
                }
            }
            if (UpdateDataDict[_tableName].All(q => q.wStatus != null)) {
                MessageBox.Show("Test Finish");
            }
            SPCount = 0;
            LoopCount = 0;
            rowNo = 0;
            run_case.IsEnabled = true;
            run_case_obo.IsEnabled = true;
            MainTab.SelectedIndex = 3;
        }

        private async Task<bool> Run_OBO(string dbname, List<GetCustomTestCaseModel> _lstTestCase, string pConnectionString = "", string test_case = "", char tbl = 'C', bool pIsNewSP = false, object pListView = null, string pTableName = "") {
            SqlConnection connection = new SqlConnection(pConnectionString);
            try {
                int _errorCode = 0;
                string _pXMLStr = string.Empty;

                ObservableCollection<GetUnitTestModel> _GetUnitTestModel = new ObservableCollection<GetUnitTestModel>();

                _lstTestCase.ForEach(q => {
                    GetUnitTestModel _item = new GetUnitTestModel() {
                        RowID = q.RowID ?? 0,
                        wTestRID = q.RowID ?? 0,
                        wParamRID = q.RowID ?? 0,
                        wVersion = string.Empty,
                        wDBName = dbname,
                        wConnectionString = pConnectionString,
                        wSPName = pIsNewSP ? q.wNewSPName : q.wSPName,
                        wParams = q.wParams,
                        wRowNo = rowNo,
                        wStartTime = null,
                        wEndTime = null,
                        wSpentTime = null,
                        wResponse = null,
                        wStatus = null,
                        wRemark = null,
                        task = null,
                        tbl = tbl
                    };
                    rowNo++;
                    _GetUnitTestModel.Add(_item);
                    UpdateDataDict[pTableName].Add(_item);
                });
                connection.Open();
                (pListView as ListView).ItemsSource = UpdateDataDict[pTableName];

                foreach (var _t in _GetUnitTestModel) {
                    try {
                        LoopCount++;

                        _t.wParams.Replace("\"\\u0000\"", "null");
                        XmlDocument _doc = Utils.JsonToXML(_t.wParams);
                        _pXMLStr = _doc.InnerXml;

                        if (_t.wParamRID != 0) {
                            await Task.Run(() => {
                                using (SqlCommand testcase = new SqlCommand("dbo.ExecuteTestCaseXML", connection)) {
                                    testcase.CommandTimeout = 180;
                                    testcase.CommandType = CommandType.StoredProcedure;

                                    testcase.Parameters.AddWithValue("@pDBName", _t.wDBName);
                                    testcase.Parameters.AddWithValue("@pSPName", _t.wSPName);
                                    testcase.Parameters.AddWithValue("@pParamStr", _pXMLStr);
                                    testcase.Parameters.AddWithValue("@pShowStr", "N");

                                    //var testcaseReader = testcase.ExecuteReader();

                                    _t.wStartTime = DateTime.Now;
                                    using (SqlDataAdapter da = new SqlDataAdapter(testcase)) {
                                        DataSet _xmlStr = new DataSet();
                                        da.Fill(_xmlStr);

                                        if (_xmlStr.Tables[0].AsEnumerable().Count() <= 1000) {
                                            _t.wResponse = JsonConvert.SerializeObject(_xmlStr);
                                        } else {
                                            _t.wResponse = "Data Too Large";
                                        }
                                    }
                                    _t.wEndTime = DateTime.Now;

                                    _t.wSpentTime = _t.wEndTime - _t.wStartTime;
                                    _t.wSpentTimeDisplay = timeSpanInSecond(_t.wSpentTime.Value);
                                    _t.wStatus = 'S';
                                    _t.wRemark = " - Success";
                                }
                            });
                        } else {
                            _t.wResponse = "No Params";
                            _t.wStatus = 'F';
                            _t.wRemark = " - Fail - No Params";
                        }

                        await System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Send,
                            (ThreadStart)delegate () {
                                txtLoopCount.Text = LoopCount.ToString() + " / " + SPCount.ToString();
                                Reset(pTableName, pListView);
                            }
                        );
                    } catch (Exception _ex) {
                        _t.wResponse = _ex.Message;
                        _t.wStatus = 'F';
                        _t.wRemark = " - Fail - " + _t.wResponse;
                    }
                }
                if (connection.State == ConnectionState.Open) {
                    connection.Close();
                }

                XElement pXML = null;
                _pXMLStr = Transform.ToXML<GetUnitTestModel>(_GetUnitTestModel.ToList()).InnerXml;
                //pXML = XElement.Parse(_pXMLStr);

                //var _json = JsonConvert.SerializeObject(_GetUnitTestModel);

                //Create the SqlCommand object
                con.Open();
                using (SqlCommand setCmd = new SqlCommand("dbo.SetTestResultXML", con)) {
                    //Specify that the SqlCommand is a stored procedure
                    setCmd.CommandTimeout = 180;
                    setCmd.CommandType = CommandType.StoredProcedure;

                    //Add the input parameters to the command object
                    //SqlParameter _xml = new SqlParameter("@pXML", SqlDbType.Xml);
                    //_xml.Value = pXML.ToString();
                    //setCmd.Parameters.Add(_xml);
                    //setCmd.Parameters.AddWithValue("@pJson", _json);
                    setCmd.Parameters.AddWithValue("@pXML", _pXMLStr);
                    setCmd.Parameters.AddWithValue("@pTable", tbl);
                    setCmd.Parameters.AddWithValue("@pDateTime", DateTimeStr);

                    //Add the output parameter to the command object
                    SqlParameter errCode = new SqlParameter();
                    errCode.ParameterName = "@pErrCode";
                    errCode.SqlDbType = SqlDbType.Int;
                    errCode.Direction = ParameterDirection.Output;
                    setCmd.Parameters.Add(errCode);

                    SqlParameter errMsg = new SqlParameter();
                    errMsg.ParameterName = "@pErrMsg";
                    errMsg.SqlDbType = SqlDbType.NVarChar;
                    errMsg.Direction = ParameterDirection.Output;
                    errMsg.Size = 200;
                    setCmd.Parameters.Add(errMsg);

                    //Open the connection and execute the query
                    setCmd.ExecuteNonQuery();

                    if (!string.IsNullOrEmpty(errMsg.Value.ToString())) {
                        throw new Exception(errMsg.Value.ToString());
                    }

                    //Retrieve the value of the output parameter
                    _errorCode = (int)errCode.Value;
                }
                if (con.State == ConnectionState.Open) {
                    con.Close();
                }

                return _errorCode == 0;
            } catch (Exception _ex) {
                MessageBox.Show("Run_OBO Error : " + _ex);
            } finally {
                if (connection.State == ConnectionState.Open) {
                    connection.Close();
                }
                if (con.State == ConnectionState.Open) {
                    con.Close();
                }
            }

            return false;
        }

        private void Save_Case_In_Case_Click(object sender, RoutedEventArgs e) {
            List<GetCustomTestListModel> _lst = new List<GetCustomTestListModel>();
            List<SetCustomTestCaseModel> _lstCase = new List<SetCustomTestCaseModel>();
            int _noParams = 0;
            MessageBoxResult _isSaved = MessageBoxResult.No;

            search_list_in_case_btn.IsEnabled = false;
            save_case_in_case_btn.IsEnabled = false;

            CaseResultStack.Visibility = Visibility.Collapsed;
            if (string.IsNullOrEmpty(case_name_in_case.Text) || string.IsNullOrWhiteSpace(case_name_in_case.Text)) {
                MessageBox.Show("Please input Case Name in Tab Case.");
                return;
            } else if (string.IsNullOrEmpty(no_param_in_case.Text) || !int.TryParse(no_param_in_case.Text, out _noParams)) {
                MessageBox.Show("Please input a valid number in Number of parameter.");
                return;
            } else {
                _isSaved = MessageBox.Show("Confirm Save?", "Save", MessageBoxButton.YesNo);

                if (_isSaved == MessageBoxResult.Yes) {
                    _lst = CustomTestListInCase.ItemsSource.Cast<GetCustomTestListModel>().ToList();

                    _lst.RemoveAll(q => q.wIsSelected == false);

                    if (_lst != null && _lst.Count() > 0) {
                        _lst.ForEach(q => _lstCase.Add(new SetCustomTestCaseModel() {
                            RowID = 0,
                            wRefRID = q.RowID,
                            wCaseName = case_name_in_case.Text,
                            wParams = string.Empty,
                            RecordState = 'I'
                        }));

                        SetCustomTestCase(_lstCase, log_from.Text, log_to.Text, _noParams);
                        CustomTestCase.ItemsSource = GetCustomTestCase(case_name_in_case.Text);
                        CaseResultStack.Visibility = Visibility.Visible;
                    }
                }
            }

            case_name_in_run.ItemsSource = GetList(GETCASEQUERY);
            case_name_in_run.Text = case_name_in_case.Text;
            search_list_in_case_btn.IsEnabled = true;
            save_case_in_case_btn.IsEnabled = true;
            MainTab.SelectedIndex = 2;
        }

        private void Save_List_Click(object sender, RoutedEventArgs e) {
            MessageBoxResult _isSaved = MessageBoxResult.No;

            if (string.IsNullOrEmpty(list_name.Text) || string.IsNullOrWhiteSpace(list_name.Text)) {
                MessageBox.Show("Please input List Name.");
                return;
            }
            search_list_btn.IsEnabled = false;
            save_list_btn.IsEnabled = false;

            _isSaved = MessageBox.Show("Confirm Save?", "Save", MessageBoxButton.YesNo);

            if (_isSaved == MessageBoxResult.Yes) {
                List<GetCustomTestListModel> _lstCustomTestList = CustomTestList.ItemsSource.Cast<GetCustomTestListModel>().ToList();

                _lstCustomTestList.RemoveAll(q => string.IsNullOrEmpty(q.wOperateName) && string.IsNullOrEmpty(q.wSPName) && string.IsNullOrEmpty(q.wNewSPName));

                _lstCustomTestList.Select(q => {
                    q.RowID = !string.IsNullOrEmpty(export_list.Text) ? 0 : q.RowID ?? 0;
                    q.wListName = !string.IsNullOrEmpty(export_list.Text) ? export_list.Text : list_name.Text;
                    q.RecordState = (q.RowID == null || q.RowID == 0 || !string.IsNullOrEmpty(export_list.Text)) ? 'I' : 'U';
                    return q;
                }).ToList();

                if (_lstCustomTestList.Any(q => string.IsNullOrEmpty(q.wOperateName))) {
                    MessageBox.Show("Please input Operation Name.");
                } else {
                    _lstCustomTestList.Where(q => string.IsNullOrEmpty(q.wSPName) || string.IsNullOrEmpty(q.wNewSPName)).Select(q => {
                        if (string.IsNullOrEmpty(q.wSPName)) {
                            q.wSPName = q.wOperateName;
                        }

                        if (string.IsNullOrEmpty(q.wNewSPName)) {
                            q.wNewSPName = q.wSPName;
                        }

                        return q;
                    }).ToList();

                    if (string.IsNullOrEmpty(export_list.Text)) {
                        _lstCustomTestList.AddRange(__customTestListToBeDeleted);
                    }

                    if (_lstCustomTestList != null && _lstCustomTestList.Count() > 0) {
                        SetCustomTestList(_lstCustomTestList);
                        list_name.ItemsSource = GetList(GETLISTQUERY);
                        list_name.Text = !string.IsNullOrEmpty(export_list.Text) ? export_list.Text : list_name.Text;
                        export_list.Text = null;
                        __customTestListToBeDeleted.Clear();
                        CustomTestList.ItemsSource = GetCustomTestList(list_name.Text);
                    }
                }
            }
            list_name_in_case.ItemsSource = GetList(GETLISTQUERY);
            list_name_in_case.Text = list_name.Text;
            search_list_btn.IsEnabled = true;
            save_list_btn.IsEnabled = true;
            MainTab.SelectedIndex = 1;
        }

        private void SaveData(List<GetUnitTestModel> pData, char tbl) {
            try {
                if (pData.Count() > 0) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetUnitTestModel>(pData).InnerXml;
                    //pXML = XElement.Parse(_pXMLStr);

                    //var _json = JsonConvert.SerializeObject(pData);

                    //Create the SqlCommand object
                    using (SqlConnection connectionSave = new SqlConnection(ConfigurationManager.ConnectionStrings["WcfLog"].ConnectionString)) {
                        connectionSave.Open();
                        using (SqlCommand setCmd = new SqlCommand("dbo.SetTestResultXML", connectionSave)) {
                            //Specify that the SqlCommand is a stored procedure
                            setCmd.CommandTimeout = 180;
                            setCmd.CommandType = CommandType.StoredProcedure;

                            //Add the input parameters to the command object
                            //SqlParameter _xml = new SqlParameter("@pXML", SqlDbType.Xml);
                            //_xml.Value = pXML.ToString();
                            //setCmd.Parameters.Add(_xml);
                            //setCmd.Parameters.AddWithValue("@pJson", _json);
                            setCmd.Parameters.AddWithValue("@pXML", _pXMLStr);
                            setCmd.Parameters.AddWithValue("@pTable", tbl);
                            setCmd.Parameters.AddWithValue("@pDateTime", DateTimeStr);

                            //Add the output parameter to the command object
                            SqlParameter errCode = new SqlParameter();
                            errCode.ParameterName = "@pErrCode";
                            errCode.SqlDbType = SqlDbType.Int;
                            errCode.Direction = ParameterDirection.Output;
                            setCmd.Parameters.Add(errCode);

                            SqlParameter errMsg = new SqlParameter();
                            errMsg.ParameterName = "@pErrMsg";
                            errMsg.SqlDbType = SqlDbType.NVarChar;
                            errMsg.Direction = ParameterDirection.Output;
                            errMsg.Size = 200;
                            setCmd.Parameters.Add(errMsg);

                            //Open the connection and execute the query
                            setCmd.ExecuteNonQuery();

                            if (!string.IsNullOrEmpty(errMsg.Value.ToString())) {
                                throw new Exception(errMsg.Value.ToString());
                            }

                            //Retrieve the value of the output parameter
                            //return (int)errCode.Value == 0;
                        }
                        connectionSave.Close();
                    }
                }
            } catch (Exception _ex) {
                MessageBox.Show("Save Error" + _ex);
            }
        }

        private void SaveDataByCase(List<GetUnitTestModel> pList) {
            if (!(pList.Where(q => q.wStatus == null).Count() > 0)) {
                SaveData(pList.Where(q => q.tbl == 'N').ToList(), 'N');
                SaveData(pList.Where(q => q.tbl == 'C').ToList(), 'C');
            }
        }

        private void Search_List_Click(object sender, RoutedEventArgs e) {
            MessageBoxResult _isSearch = MessageBoxResult.No;

            search_list_btn.IsEnabled = false;
            save_list_btn.IsEnabled = false;

            if (string.IsNullOrEmpty(list_name.Text) || string.IsNullOrWhiteSpace(list_name.Text)) {
                MessageBox.Show("Please input List Name.");
                return;
            } else {
                if (CustomTestList.ItemsSource != null && CustomTestList.ItemsSource.Cast<GetCustomTestListModel>().Count() > 0) {
                    _isSearch = MessageBox.Show("Confirm Search?", "Search", MessageBoxButton.YesNo);
                } else {
                    _isSearch = MessageBoxResult.Yes;
                }

                if (_isSearch == MessageBoxResult.Yes) {
                    CustomTestList.ItemsSource = GetCustomTestList(list_name.Text);
                    __customTestListToBeDeleted.Clear();
                }
            }
            search_list_btn.IsEnabled = true;
            save_list_btn.IsEnabled = true;
        }

        private void Search_List_In_Case_Click(object sender, RoutedEventArgs e) {
            MessageBoxResult _isSearch = MessageBoxResult.No;

            search_list_in_case_btn.IsEnabled = false;
            save_case_in_case_btn.IsEnabled = false;

            if (string.IsNullOrEmpty(list_name_in_case.Text) || string.IsNullOrWhiteSpace(list_name_in_case.Text)) {
                MessageBox.Show("Please input List Name in Tab Case.");
                return;
            } else {
                if (CustomTestListInCase.ItemsSource != null && CustomTestListInCase.ItemsSource.Cast<GetCustomTestListModel>().Count() > 0) {
                    _isSearch = MessageBox.Show("Confirm Search?", "Search", MessageBoxButton.YesNo);
                } else {
                    _isSearch = MessageBoxResult.Yes;
                }

                if (_isSearch == MessageBoxResult.Yes) {
                    List<GetCustomTestListModel> _lst = GetCustomTestList(list_name_in_case.Text);
                    _lst.Select(q => { q.wIsSelected = false; return q; }).ToList();
                    CustomTestListInCase.ItemsSource = _lst;
                }
            }

            search_list_in_case_btn.IsEnabled = true;
            save_case_in_case_btn.IsEnabled = true;
        }

        private void SetCustomTestCase(List<SetCustomTestCaseModel> pLst, string pLogFrom, string pLogTo, int pNoParams) {
            try {
                string _pXMLStr = Transform.ToXML<SetCustomTestCaseModel>(pLst).InnerXml;

                con.Open();
                using (SqlCommand cmd = new SqlCommand("dbo.SetCustomTestCase", con)) {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@pXML", _pXMLStr);
                    cmd.Parameters.AddWithValue("@pLogFrom", pLogFrom);
                    cmd.Parameters.AddWithValue("@pLogTo", pLogTo);
                    cmd.Parameters.AddWithValue("@pNoParams", pNoParams);

                    SqlParameter errCode = new SqlParameter();
                    errCode.ParameterName = "@pErrCode";
                    errCode.SqlDbType = SqlDbType.Int;
                    errCode.Direction = ParameterDirection.Output;
                    cmd.Parameters.Add(errCode);

                    SqlParameter errMsg = new SqlParameter();
                    errMsg.ParameterName = "@pErrMsg";
                    errMsg.SqlDbType = SqlDbType.NVarChar;
                    errMsg.Direction = ParameterDirection.Output;
                    errMsg.Size = 200;
                    cmd.Parameters.Add(errMsg);

                    cmd.ExecuteNonQuery();

                    if (!string.IsNullOrEmpty(errMsg.Value.ToString()) || errCode.Value.ToDouble() > 0) {
                        throw new Exception(errMsg.Value.ToString());
                    }
                }
                con.Close();
            } catch (Exception _ex) {
                MessageBox.Show("SetCustomTestCase Error : " + _ex);
            }
        }

        private void SetCustomTestList(List<GetCustomTestListModel> pLst) {
            try {
                string _pXMLStr = Transform.ToXML<GetCustomTestListModel>(pLst).InnerXml;

                con.Open();
                using (SqlCommand cmd = new SqlCommand("dbo.SetCustomTestList", con)) {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@pXML", _pXMLStr);

                    SqlParameter errCode = new SqlParameter();
                    errCode.ParameterName = "@pErrCode";
                    errCode.SqlDbType = SqlDbType.Int;
                    errCode.Direction = ParameterDirection.Output;
                    cmd.Parameters.Add(errCode);

                    SqlParameter errMsg = new SqlParameter();
                    errMsg.ParameterName = "@pErrMsg";
                    errMsg.SqlDbType = SqlDbType.NVarChar;
                    errMsg.Direction = ParameterDirection.Output;
                    errMsg.Size = 200;
                    cmd.Parameters.Add(errMsg);

                    cmd.ExecuteNonQuery();

                    if (!string.IsNullOrEmpty(errMsg.Value.ToString()) || errCode.Value.ToDouble() > 0) {
                        throw new Exception(errMsg.Value.ToString());
                    }
                }
                con.Close();
            } catch (Exception _ex) {
                MessageBox.Show("SetCustomTestList Error : " + _ex);
            }
        }

        private string timeSpanInSecond(TimeSpan wTimespan) {
            int days = wTimespan.Days;
            int hours = wTimespan.Hours + days * 24;
            int minutes = wTimespan.Minutes + hours * 60;
            double seconds = Convert.ToDouble(wTimespan.Seconds) + Convert.ToDouble(minutes) * 60 + Convert.ToDouble(wTimespan.Milliseconds) / 1000;
            return seconds.ToString() + "s";
        }
    }
}