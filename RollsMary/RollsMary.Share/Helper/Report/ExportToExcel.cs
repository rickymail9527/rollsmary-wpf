namespace RollsMary.Share.Helper.Report {
    using DevExpress.Xpf.Grid;
    using GalaSoft.MvvmLight.Messaging;
    using Global;
    using Microsoft.CSharp.RuntimeBinder;
    using RollsMary.Share.Resources;
    using System;
    using System.Collections.Generic;
    using System.Collections.ObjectModel;
    using System.Diagnostics;
    using System.Dynamic;
    using System.IO;
    using System.Linq;
    using System.Linq.Expressions;
    using System.Reflection;
    using System.Runtime.CompilerServices;
    using System.Windows;
    using System.Windows.Controls;
    using System.Windows.Data;
    using System.Windows.Input;
    using System.Windows.Media;
    using Excel = Microsoft.Office.Interop.Excel;

    public static class ExportToExcel {

        public static void Export<T>(List<T> pData) where T : class {
            ReportExport<T, List<T>> _s = new ReportExport<T, List<T>>();
            _s.DataToExport = pData;
            _s.ShowAll = true;
            _s.CreateExcelRef();
            Dictionary<string, BindingData> _headersPairs = _s.CreateHeaderPairs();
            _s.GenerateReport(_headersPairs);
        }

        public static void ExportFromListView<T>(ListView pList) where T : class {
            ExportFromListView<T>(pList, null);
        }

        public static void ExportFromListView<T>(ListView pList, object pItemsSource, bool pIsSourceFromList = false) where T : class {
            Messenger.Default.Send(new Models.UpdateExportLocationMessage { pFrom = "Base_ListViewExport" });
            ReportExport<T, List<T>> _s = new ReportExport<T, List<T>>();

            if (pItemsSource == null && pList != null)
                pItemsSource = pList.ItemsSource;

            if (pItemsSource == null || _s.DataToExport == null || _s.DataToExport.Count() == 0) {
                if (pItemsSource is IEnumerable<T>)
                    _s.DataToExport = (pItemsSource as IEnumerable<T>).ToList();
                else if (pItemsSource is List<T>)
                    _s.DataToExport = pItemsSource as List<T>;
                else if (pItemsSource is ListCollectionView && (pItemsSource as ListCollectionView).OfType<T>() != null)
                    _s.DataToExport = (pItemsSource as ListCollectionView).OfType<T>().ToList();
                else if (pItemsSource is ObservableCollection<T>)
                    _s.DataToExport = (pItemsSource as ObservableCollection<T>).ToList();

                else
                    return;
            }

            _s.ShowAll = false;

            Dictionary<string, BindingData> _bindingDataDict;

            _bindingDataDict = new Dictionary<string, BindingData>();
            _s.ListViewHeaderList = new List<string>();

            //Fix 有些ListView沒有用到Columns
            if (pList.View == null) {
                return;
            }

            foreach (GridViewColumn _vc in ((GridView)pList.View).Columns) {
                // if (_vc.Header != null && _vc.Header.ToString() != "") {
                try {
                    if (_vc.Width == 0) {
                        continue;
                    }
                    string _header = (_vc.Header ?? "").ToString();
                    string _bindingFieldName = "";
                    List<string> _textList = new List<string>();
                    IValueConverter _converter = null;
                    object _converterParam = null;

                    List<GridViewHeaderRowPresenter> _gvhrpList = pList.GetVisualDescendants<GridViewHeaderRowPresenter>().ToList();

                    if (_gvhrpList == null || _gvhrpList.Count() == 0)
                        continue;

                    int _colIdx = _gvhrpList[0].Columns.IndexOf(_vc);

                    if (_colIdx < 0)
                        continue;

                    //Header
                    //當使用checkbox做title時會出現_header不為空，但此時并不想打印這列（e.g. CRM->預訂->酒店查詢）
                    if (string.IsNullOrEmpty(_header.Trim()) || _header.Contains("CheckBox")) {
                        GridViewHeaderRowPresenter _gvhrp = _gvhrpList[0];
                        if (_gvhrp != null && _gvhrp.Columns[_colIdx] != null && _gvhrp.Columns[_colIdx].HeaderTemplate != null) {
                            object _do = _gvhrp.Columns[_colIdx].HeaderTemplate.LoadContent().GetVisualDescendants<TextBlock>().FirstOrDefault();
                            if (_do != null) {
                                if (_do is TextBlock) {
                                    TextBlock _tb = _do as TextBlock;
                                    if (_tb != null & !string.IsNullOrEmpty(_tb.Text)) {
                                        _header = _tb.Text;
                                    }
                                }


                            }
                        }

                        if (string.IsNullOrEmpty(_header) || _header.Contains("CheckBox")) {
                            continue;
                        }
                    }

                    //Get converter
                    List<GridViewRowPresenter> _gvrpList = pList.GetVisualDescendants<GridViewRowPresenter>().ToList();

                    if (_gvrpList == null || _gvrpList.Count() == 0)
                        continue;

                    string _textValue = string.Empty;
                    foreach (GridViewRowPresenter _gvrp in _gvrpList) {
                        _textValue = string.Empty;
                        DependencyObject _do = VisualTreeHelper.GetChild(_gvrp, _colIdx);
                        if (_do == null)
                            break;

                        if (_do is TextBlock) {
                            TextBlock _tb = _do as TextBlock;

                            if (_tb != null && _tb.GetBindingExpression(TextBlock.TextProperty) != null) {
                                if (_tb.GetBindingExpression(TextBlock.TextProperty) != null && _tb.GetBindingExpression(TextBlock.TextProperty).ParentBinding != null) {
                                    _converter = _tb.GetBindingExpression(TextBlock.TextProperty).ParentBinding.Converter as IValueConverter;
                                    _converterParam = _tb.GetBindingExpression(TextBlock.TextProperty).ParentBinding.ConverterParameter;
                                }
                                if (string.IsNullOrEmpty(_textValue)) {
                                    _textValue = _tb.Text;
                                }

                                if (_vc.DisplayMemberBinding == null)
                                    _bindingFieldName = _tb.GetBindingExpression(TextBlock.TextProperty).ResolvedSourcePropertyName;
                            }
                        } else {
                            List<TextBlock> _tbList = Utils.FindVisualChildren<TextBlock>(_do).ToList();

                            if (_tbList != null && _tbList.Where(w => w.Text != null).Count() > 0) {
                                int _idx = _tbList.IndexOf(_tbList.Where(w => !string.IsNullOrEmpty(w.Text) && w.Visibility == Visibility.Visible).FirstOrDefault());

                                if (_idx >= 0) {
                                    if (string.IsNullOrEmpty(_textValue)) {
                                        _textValue = _tbList[_idx].Text;
                                    }
                                    if (_tbList[_idx].GetBindingExpression(TextBlock.TextProperty) != null) {
                                        if (_tbList[_idx].GetBindingExpression(TextBlock.TextProperty) != null && _tbList[_idx].GetBindingExpression(TextBlock.TextProperty).ParentBinding != null) {
                                            _converter = _tbList[_idx].GetBindingExpression(TextBlock.TextProperty).ParentBinding.Converter as IValueConverter;
                                            _converterParam = _tbList[_idx].GetBindingExpression(TextBlock.TextProperty).ParentBinding.ConverterParameter;
                                        }

                                        if (_vc.DisplayMemberBinding == null)
                                            _bindingFieldName = _tbList[_idx].GetBindingExpression(TextBlock.TextProperty).ResolvedSourcePropertyName;
                                    }
                                }
                            }
                            // Button
                            if (string.IsNullOrEmpty(_bindingFieldName)) {
                                List<Button> _bList = Utils.FindVisualChildren<Button>(_do).ToList();

                                if (_bList != null && _bList.Where(w => w.Content != null).Count() > 0) {
                                    int _idx = _bList.IndexOf(_bList.Where(w => w.Content != null && w.Visibility == Visibility.Visible).FirstOrDefault());

                                    if (_idx >= 0) {
                                        if (_bList[_idx].GetBindingExpression(ContentControl.ContentProperty) != null) {
                                            if (_bList[_idx].GetBindingExpression(ContentControl.ContentProperty) != null && _bList[_idx].GetBindingExpression(ContentControl.ContentProperty).ParentBinding != null) {
                                                _converter = _bList[_idx].GetBindingExpression(ContentControl.ContentProperty).ParentBinding.Converter as IValueConverter;
                                                _converterParam = _bList[_idx].GetBindingExpression(ContentControl.ContentProperty).ParentBinding.ConverterParameter;
                                            }

                                            if (_vc.DisplayMemberBinding == null)
                                                _bindingFieldName = _bList[_idx].GetBindingExpression(ContentControl.ContentProperty).ResolvedSourcePropertyName;
                                        }
                                    }
                                }

                            }
                            //TextBox
                            if (string.IsNullOrEmpty(_bindingFieldName)) {
                                List<TextBox> _bList = Utils.FindVisualChildren<TextBox>(_do).ToList();

                                if (_bList != null && _bList.Where(w => w.Text != null && w.Visibility == Visibility.Visible).Count() > 0) {
                                    int _idx = _bList.IndexOf(_bList.Where(w => w.Text != null).FirstOrDefault());

                                    if (_idx >= 0) {
                                        if (_bList[_idx].GetBindingExpression(TextBox.TextProperty) != null) {
                                            if (_bList[_idx].GetBindingExpression(TextBox.TextProperty) != null && _bList[_idx].GetBindingExpression(TextBox.TextProperty).ParentBinding != null) {
                                                _converter = _bList[_idx].GetBindingExpression(TextBox.TextProperty).ParentBinding.Converter as IValueConverter;
                                                _converterParam = _bList[_idx].GetBindingExpression(TextBox.TextProperty).ParentBinding.ConverterParameter;
                                            }

                                            if (_vc.DisplayMemberBinding == null)
                                                _bindingFieldName = _bList[_idx].GetBindingExpression(TextBox.TextProperty).ResolvedSourcePropertyName;
                                        }
                                    }
                                }
                            }

                            //CheckBox
                            if (string.IsNullOrEmpty(_bindingFieldName)) {
                                List<CheckBox> _bList = Utils.FindVisualChildren<CheckBox>(_do).ToList();

                                if (_bList != null && _bList.Where(w => w.Visibility == Visibility.Visible).Count() > 0) {
                                    int _idx = _bList.IndexOf(_bList.Where(w => w.Visibility == Visibility.Visible).FirstOrDefault());

                                    if (_idx >= 0) {
                                        _textValue = (_bList[_idx].IsChecked == true) ? "√" : " ";
                                        //CheckBox如果是從db取得數據，才需要Get bindingFieldName
                                        // if (!pIsSourceFromList) {
                                        if (_bList[_idx].GetBindingExpression(CheckBox.IsCheckedProperty) != null) {
                                            if (_bList[_idx].GetBindingExpression(CheckBox.IsCheckedProperty) != null && _bList[_idx].GetBindingExpression(CheckBox.IsCheckedProperty).ParentBinding != null) {
                                                _converter = _bList[_idx].GetBindingExpression(CheckBox.IsCheckedProperty).ParentBinding.Converter as IValueConverter;
                                                _converterParam = _bList[_idx].GetBindingExpression(CheckBox.IsCheckedProperty).ParentBinding.ConverterParameter;
                                            }

                                            if (_vc.DisplayMemberBinding == null) {
                                                _bindingFieldName = _bList[_idx].GetBindingExpression(CheckBox.IsCheckedProperty).ResolvedSourcePropertyName;
                                                if (!string.IsNullOrEmpty(_bindingFieldName) && _converter == null) {
                                                    _converterParam = "Flag_CheckBox_True_False";
                                                }
                                            }
                                        }
                                        // }

                                    }

                                }

                            }

                            //ComboBox
                            if (string.IsNullOrEmpty(_bindingFieldName) || _bindingFieldName == "Title") {
                                List<ComboBox> _bList = Utils.FindVisualChildren<ComboBox>(_do).ToList();

                                if (_bList != null && _bList.Where(w => w.Text != null).Count() > 0) {
                                    int _idx = _bList.IndexOf(_bList.Where(w => w.SelectedItem != null && w.Visibility == Visibility.Visible).FirstOrDefault());

                                    if (_idx >= 0) {
                                        ComboBoxItem _comboBoxItem = _bList[_idx].SelectedItem as ComboBoxItem;
                                        if (_comboBoxItem != null) {
                                            // _textValue = _comboBoxItem.Content
                                        }
                                        if (_bList[_idx].GetBindingExpression(ComboBox.SelectedValueProperty) != null) {
                                            //   if (_bList[_idx].GetBindingExpression(ComboBox.SelectedValuePathProperty) != null && _bList[_idx].GetBindingExpression(ComboBox.SelectedValuePathProperty).ParentBinding != null) {
                                            //  _converter = _bList[_idx].GetBindingExpression(ContentControl.ContentProperty).ParentBinding.Converter as IValueConverter;
                                            //  _converterParam = _bList[_idx].GetBindingExpression(ContentControl.ContentProperty).ParentBinding.ConverterParameter;
                                            _converter = new Converters.OptionConverter() as IValueConverter;
                                            _converterParam = _bList[_idx].ItemsSource;
                                            //  }

                                            if (_vc.DisplayMemberBinding == null)
                                                _bindingFieldName = _bList[_idx].GetBindingExpression(ComboBox.SelectedValueProperty).ResolvedSourcePropertyName;
                                        } else if (_bList[_idx].GetBindingExpression(ComboBox.SelectedItemProperty) != null) {

                                            if (_bList[_idx].GetBindingExpression(ComboBox.SelectedItemProperty).ParentBinding != null) {
                                                _converter = _bList[_idx].GetBindingExpression(ComboBox.SelectedItemProperty).ParentBinding.Converter;
                                                _converterParam = _bList[_idx].GetBindingExpression(ComboBox.SelectedItemProperty).ParentBinding.ConverterParameter;
                                                if (_converterParam == null) {
                                                    _converterParam = _bList[_idx].ItemsSource;
                                                }
                                            }

                                            _bindingFieldName = _bList[_idx].GetBindingExpression(ComboBox.SelectedItemProperty).ResolvedSourcePropertyName;

                                        }

                                    }
                                }
                            }

                            if (!string.IsNullOrEmpty(_bindingFieldName) || (_vc.DisplayMemberBinding != null && _converter != null)) {
                                if (!pIsSourceFromList) {
                                    break;
                                }
                                //直接from ListView Data的，Combox取得的Key是不正確的，所以要加上特殊處理，直接取值
                                if (_bindingFieldName.StartsWith("w")) {
                                    break;
                                }

                            }

                            if (pIsSourceFromList) {
                                _textList.Add(_textValue);
                            }

                        }
                    }

                    if (_vc.DisplayMemberBinding != null)
                        _bindingFieldName = ((System.Windows.Data.Binding)_vc.DisplayMemberBinding).Path.Path;

                    if (string.IsNullOrEmpty(_bindingFieldName) && pIsSourceFromList) {
                        _bindingFieldName = "TempFieldName" + _colIdx.ToString();
                        _converter = null;
                    }


                    if (_bindingFieldName == "")
                        continue;



                    if ((_vc.Header is GridViewColumnHeader) && (_vc.Header as GridViewColumnHeader).Visibility == Visibility.Collapsed) {
                        _header = " ";
                    }

                    if (!string.IsNullOrEmpty(_bindingFieldName) && !string.IsNullOrEmpty(_header)) {
                        if (_header.Contains("System.Windows.Controls.GridViewColumnHeader:")) {
                            _header = _header.Replace("System.Windows.Controls.GridViewColumnHeader:", "");
                        }
                        _s.ListViewHeaderList.Add(_header);
                        _bindingDataDict[_bindingFieldName] = new BindingData() { Header = _header, TextList = _textList, Converter = _converter, ConverterParam = _converterParam };
                    }
                } catch (Exception ex) {
                    _s.ListViewHeaderList.Add("Error");
                    _bindingDataDict["Error"] = new BindingData() { Header = ex.Message };
                }

            }
            //}


            if (_bindingDataDict.Count() > 0) {
                _s.CreateExcelRef();
                _s.GenerateReport(_bindingDataDict);
            } else {
                MessageBox.Show(Lang.global_msgInfoExportColumnsZero);
            }
        }



        public static void ExportFromDataGridView<T>(DataGrid pList, object pItemsSource) where T : class {
            ReportExport<T, List<T>> _s = new ReportExport<T, List<T>>();

            if (pItemsSource == null && pList != null)
                pItemsSource = pList.ItemsSource;

            if (pItemsSource == null || _s.DataToExport == null || _s.DataToExport.Count() == 0) {
                if (pItemsSource is IEnumerable<T>)
                    _s.DataToExport = (pItemsSource as IEnumerable<T>).ToList();
                else if (pItemsSource is List<T>)
                    _s.DataToExport = pItemsSource as List<T>;
                else if (pItemsSource is ListCollectionView && (pItemsSource as ListCollectionView).OfType<T>() != null)
                    _s.DataToExport = (pItemsSource as ListCollectionView).OfType<T>().ToList();
                else if (pItemsSource is ObservableCollection<T>)
                    _s.DataToExport = (pItemsSource as ObservableCollection<T>).ToList();

                else
                    return;
            }

            _s.ShowAll = false;

            Dictionary<string, BindingData> _bindingDataDict;

            _bindingDataDict = new Dictionary<string, BindingData>();
            _s.ListViewHeaderList = new List<string>();

            foreach (DataGridColumn _vc in ((DataGrid)pList).Columns) {
                if (_vc.Header != null && _vc.Header.ToString() != "") {
                    string _bindingFieldName = "";
                    IValueConverter _converter = null;
                    object _converterParam = null;


                    if (_vc is DataGridTextColumn) {
                        string _header = _vc.Header.ToString();
                        if ((_vc as DataGridTextColumn).Binding is Binding) {
                            Binding _binding = (_vc as DataGridTextColumn).Binding as Binding;

                            _bindingFieldName = _binding.Path.Path;
                            _converter = _binding.Converter;
                            _converterParam = _binding.ConverterParameter;

                            if (!string.IsNullOrEmpty(_bindingFieldName) && !string.IsNullOrEmpty(_header)) {
                                _s.ListViewHeaderList.Add(_header);
                                _bindingDataDict[_bindingFieldName] = new BindingData() { Header = _header, Converter = _converter, ConverterParam = _converterParam };
                            }
                        }

                    }

                }
            }
            if (_bindingDataDict.Count() > 0) {
                _s.CreateExcelRef();
                _s.GenerateReport(_bindingDataDict);
            } else {
                MessageBox.Show(Lang.global_msgInfoExportColumnsZero);
            }
        }

        public static void ExportFromGridControl<T>(GridControl pList, object pItemsSource) where T : class {
            ReportExport<T, List<T>> _s = new ReportExport<T, List<T>>();

            if (pItemsSource == null && pList != null)
                pItemsSource = pList.ItemsSource;

            if (pItemsSource == null || _s.DataToExport == null || _s.DataToExport.Count() == 0) {
                if (pItemsSource is IEnumerable<T>)
                    _s.DataToExport = (pItemsSource as IEnumerable<T>).ToList();
                else if (pItemsSource is List<T>)
                    _s.DataToExport = pItemsSource as List<T>;
                else if (pItemsSource is ListCollectionView && (pItemsSource as ListCollectionView).OfType<T>() != null)
                    _s.DataToExport = (pItemsSource as ListCollectionView).OfType<T>().ToList();
                else if (pItemsSource is ObservableCollection<T>)
                    _s.DataToExport = (pItemsSource as ObservableCollection<T>).ToList();

                else
                    return;
            }

            _s.ShowAll = false;
            Dictionary<string, BindingData> _bindingDataDict;
            _bindingDataDict = new Dictionary<string, BindingData>();
            _s.ListViewHeaderList = new List<string>();

            foreach (GridColumn _vc in pList.Columns) {
                string _bindingFieldName = "";
                IValueConverter _converter = null;
                object _converterParam = null;
                string _header = _vc.Header.ToString();

                Binding _binding = _vc.Binding as Binding;
                if (_binding != null) {
                    _bindingFieldName = _binding.Path.Path.Replace("RowData.Row.", "");
                    _converter = _binding.Converter;
                    _converterParam = _binding.ConverterParameter;
                }

                if (!string.IsNullOrEmpty(_bindingFieldName) && !string.IsNullOrEmpty(_header)) {
                    _s.ListViewHeaderList.Add(_header);
                    _bindingDataDict[_bindingFieldName] = new BindingData() { Header = _header, Converter = _converter, ConverterParam = _converterParam };
                }
            }

            if (_bindingDataDict.Count() > 0) {
                _s.CreateExcelRef();
                _s.GenerateReport(_bindingDataDict);
            } else {
                MessageBox.Show(Lang.global_msgInfoExportColumnsZero);
            }
        }


    }

    public class BindingData {
        public string Header { get; set; }

        public List<string> TextList { get; set; }
        public IValueConverter Converter { get; set; }

        public object ConverterParam { get; set; }
    }

    /// <summary>
    /// Class for generator of Excel file
    /// </summary>
    /// <typeparam name="T"></typeparam>
    /// <typeparam name="U"></typeparam>
    public class ReportExport<T, U>
        where T : class
        where U : List<T> {
        public List<T> DataToExport;
        public List<string> ListViewHeaderList = new List<string>();
        public bool ShowAll = false;

        // Excel object references.
        private Excel.Application __excelApp = null;

        private Excel.Workbooks __books = null;
        private Excel._Workbook __book = null;
        private Excel.Sheets __sheets = null;
        private Excel._Worksheet __sheet = null;
        private Excel.Range __range = null;
        private Excel.Font __font = null;

        // Optional argument variable
        private object __optionalValue = Missing.Value;

        /// <summary>
        /// Generate report and sub functions
        /// </summary>
        public void GenerateReport(Dictionary<string, BindingData> pBindingDataDict) {
            try {
                if (DataToExport != null) {
                    if (DataToExport.Count != 0) {
                        Mouse.SetCursor(Cursors.Wait);
                        SetHeaders(pBindingDataDict);
                        FillSheet(pBindingDataDict);
                        //  OpenReport();
                        object misValue = System.Reflection.Missing.Value;
                        string _path = GetPath();
                        //  __book.Save();
                        __book.SaveAs(_path, Excel.XlFileFormat.xlOpenXMLWorkbook, misValue, misValue, misValue, misValue, Excel.XlSaveAsAccessMode.xlExclusive, misValue, misValue, misValue, misValue, misValue);
                        __book.Close(true, misValue, misValue);
                        __excelApp.Quit();
                        Mouse.SetCursor(Cursors.Arrow);

                        Process _process = new Process();
                        _process.StartInfo.FileName = "Excel.exe";
                        _process.StartInfo.Arguments = "\"" + _path + "\"";
                        // handle dual monitor 問題,open popup 同 excel 要係 Rollsmary App 同一個 monitor
                        if (Func.IsDueMonitor()) {
                            _process.Start();
                            System.Threading.Thread.Sleep(500);
                            try {
                                _process.WaitForInputIdle(1000);
                                IntPtr id = _process.MainWindowHandle;
                                if (id != null) {
                                    int _x = SysInfo.RollsMaryLocationLeft;
                                    int _y = SysInfo.RollsMaryLocationTop;
                                    int _width = SysInfo.RollsMaryLocationWidth;
                                    int _height = SysInfo.RollsMaryLocationHeight;
                                    Func.SetActiveWindow(_process.MainWindowHandle);
                                    System.Threading.Thread.Sleep(90);
                                    Func.MoveWindow(_process.MainWindowHandle, _x, _y, _width, _height, true);
                                    //MessageBox.Show(string.Format("x:{0},y:{1},w:{2},h:{3}", _x, _y, _width, _height));

                                }



                            } catch (Exception _ex) {
                                MessageBox.Show(_ex.Message);
                            }
                        } else {
                            _process.Start();
                        }

                    }
                }
            } catch (Exception _ex) {
                MessageBox.Show("Error while generating Excel report" + _ex.Message);
            } finally {
                ReleaseObject(__sheet);
                ReleaseObject(__sheets);
                ReleaseObject(__book);
                ReleaseObject(__books);
                ReleaseObject(__excelApp);
            }
        }


        private string GetPath() {

            string _pathTemp = Path.GetTempPath();
            // Get random file name without extension
            string _extention = ".xlsx";
            string _file = "Xls";

            _file += "Report";

            _file += "_" + DateTime.Now.ToString("yyyy_MM_dd_HH_mm_ss");
            // Get file path
            string _path = Path.Combine(_pathTemp, _file + _extention);
            return _path;
        }
        /// <summary>
        /// Make MS Excel application visible
        /// </summary>
        private void OpenReport() {
            try {
                int _screenCount = System.Windows.Forms.Screen.AllScreens.Count();
                if (_screenCount > 1 || _screenCount == 1) {
                    var _mainScreen = System.Windows.Forms.Screen.AllScreens.Where(s => s.Primary).FirstOrDefault();
                    if (_mainScreen != null) {
                        __excelApp.Left = _mainScreen.WorkingArea.Left + 10;
                        __excelApp.Top = _mainScreen.WorkingArea.Top + 10;
                    }
                }

            } catch (Exception _ex) {
                MessageBox.Show(_ex.Message + _ex.StackTrace);
            }
            __excelApp.Visible = true;
        }

        /// <summary>
        /// Populate the Excel sheet
        /// </summary>
        /// <param name="pHeaders"></param>
        private void FillSheet(Dictionary<string, BindingData> pBindingDataDict) {
            WriteData(pBindingDataDict);
        }

        /// <summary>
        /// Write data into the Excel sheet
        /// </summary>
        /// <param name="pBindingDataDict"></param>
        private void WriteData(Dictionary<string, BindingData> pBindingDataDict) {
            __range[0, 1].Value = Lang.txtPrintDate;
            __range[0, 2].Value = DateTime.Now.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATEMINUTE);
            object[,] objData = new object[DataToExport.Count, pBindingDataDict.Count()];

            for (int yIdx = 0; yIdx < DataToExport.Count; yIdx++) {
                var item = DataToExport[yIdx];

                int _xIdx = 0;
                for (int i = 0; i < pBindingDataDict.Count(); i++) {
                    if (ShowAll || ListViewHeaderList.Contains(pBindingDataDict.ElementAt(i).Value.Header.ToString())) {
                        Object _data = null;
                        IValueConverter _converter = pBindingDataDict.ElementAt(i).Value.Converter;
                        object _converterParam = pBindingDataDict.ElementAt(i).Value.ConverterParam;
                        try {
                            if (typeof(T) is object) {
                                string _fileName = pBindingDataDict.ElementAt(i).Key.ToString();
                                _fileName = (_fileName ?? "").Trim();
                                if (item.GetType().GetProperty(_fileName) != null) {
                                    _data = item.GetType().GetProperty(_fileName).GetValue(item, null);
                                } else {
                                    _data = GetProperty(item, _fileName);
                                }

                            } else {

                                _data = typeof(T).InvokeMember(pBindingDataDict.ElementAt(i).Key.ToString(), BindingFlags.GetProperty, null, item, null);

                            }
                        } catch (Exception _ex) {
                            _data = _ex.Message;

                        }
                        if (_data is DateTime) {
                            if (_converter != null)
                                _data = _converter.Convert(_data, null, _converterParam, null);
                            else {
                                _data = ((DateTime)_data).ToString(Global.Constants.ConstantString.STR_DATETIME);
                            }
                            objData[yIdx, _xIdx] = " " + ((_data == null) ? "" : _data.ToString());//Date toString 后還有問題，所以加個空格
                        } else {
                            if (_converter != null || (_converterParam != null && _converterParam.ToString() == "Flag_CheckBox_True_False")) {
                                if (_converter != null) {
                                    _data = _converter.Convert(_data, null, _converterParam, null);
                                    if (_data is Models.Option) {
                                        _data = (_data as Models.Option).Title;
                                    }
                                }

                                if (_converter is Converters.BoolYNConverter || _converter is Converters.CheckBoxValConverter || _converter is Converters.CheckBoxEmptyStrConverter || (_converterParam != null && _converterParam.ToString() == "Flag_CheckBox_True_False") || _converter is Converters.ComparisonToValueConverter) {
                                    if (_data != null) {
                                        if (_data.ToString().ToUpper().Trim() == "TRUE") {
                                            _data = "√";
                                        } else if (_data.ToString().ToUpper().Trim() == "FALSE") {
                                            _data = "";
                                        }
                                    }
                                } else if (_converter is Converters.Amount10kConvertor && !pBindingDataDict.ElementAt(i).Value.Header.ToString().Contains(Lang.global_txtTenk)) {
                                    if (_data != null && !string.IsNullOrEmpty(_data.ToString().Trim())) {
                                        _data = _data + " " + Lang.global_txtTenk;
                                    }

                                }

                            }
                            if (_data == null || string.IsNullOrEmpty(_data.ToString())) {
                                if (pBindingDataDict.ElementAt(i).Value != null && pBindingDataDict.ElementAt(i).Value.TextList != null && pBindingDataDict.ElementAt(i).Value.TextList.Count() == DataToExport.Count()) {
                                    _data = pBindingDataDict.ElementAt(i).Value.TextList[yIdx];
                                }

                            }

                            if (_data != null && _data is string && !_data.ToString().Contains(Lang.global_txtTenk)) {
                                _data = "'" + _data;
                            }

                            objData[yIdx, _xIdx] = (_data == null) ? "" : _data.ToString();
                        }
                        _xIdx++;
                    }
                }
            }

            AddExcelRows("A3", DataToExport.Count, ShowAll ? pBindingDataDict.Count : ListViewHeaderList.Count(), objData);
            AutoFitColumns("A2", DataToExport.Count + 1, ShowAll ? pBindingDataDict.Count : ListViewHeaderList.Count());
        }


        public static object GetProperty(object o, string propertyName) {
            if (o == null) {
                //throw new ArgumentNullException("o");
                return null;
            }
            if (propertyName == null) {
                //throw new ArgumentNullException("member");
                return null;
            }
            Type scope = o.GetType();
            IDynamicMetaObjectProvider provider = o as IDynamicMetaObjectProvider;
            if (provider != null) {
                ParameterExpression param = System.Linq.Expressions.Expression.Parameter(typeof(object));
                DynamicMetaObject mobj = provider.GetMetaObject(param);
                GetMemberBinder binder = (GetMemberBinder)Microsoft.CSharp.RuntimeBinder.Binder.GetMember(0, propertyName, scope, new CSharpArgumentInfo[] { CSharpArgumentInfo.Create(0, null) });
                DynamicMetaObject ret = mobj.BindGetMember(binder);
                BlockExpression final = System.Linq.Expressions.Expression.Block(
                    System.Linq.Expressions.Expression.Label(CallSiteBinder.UpdateLabel),
                    ret.Expression
                );
                System.Linq.Expressions.LambdaExpression lambda = System.Linq.Expressions.Expression.Lambda(final, param);
                Delegate del = lambda.Compile();
                return del.DynamicInvoke(o);
            } else {
                if (o.GetType().GetProperty(propertyName, BindingFlags.Public | BindingFlags.Instance) != null) {
                    return o.GetType().GetProperty(propertyName, BindingFlags.Public | BindingFlags.Instance).GetValue(o, null);
                } else {
                    return string.Empty;
                }

            }
        }
        /// <summary>
        /// Method to make columns auto fit according to data
        /// </summary>
        /// <param name="startRange"></param>
        /// <param name="rowCount"></param>
        /// <param name="colCount"></param>
        private void AutoFitColumns(string startRange, int rowCount, int colCount) {
            __range = __sheet.get_Range(startRange, __optionalValue);
            __range = __range.get_Resize(rowCount, colCount);
            __range.Columns.AutoFit();
        }

        /// <summary>
        /// Create header from the properties
        /// </summary>
        /// <returns></returns>
        public Dictionary<string, BindingData> CreateHeaderPairs() {
            PropertyInfo[] _headerInfo = typeof(T).GetProperties();

            // Create an array for the headers and add it to the
            // worksheet starting at cell A1.
            List<object> _objHeaders = new List<object>();
            for (int n = 0; n < _headerInfo.Length; n++) {
                _objHeaders.Add(_headerInfo[n].Name);
            }

            Dictionary<string, BindingData> _rtn = new Dictionary<string, BindingData>();
            _objHeaders.ForEach(e => _rtn.Add(e.ToString(), new BindingData() { Header = e.ToString(), Converter = null, ConverterParam = null }));

            return _rtn;
        }

        public void SetHeaders(Dictionary<string, BindingData> pHeaderPairs) {
            var _headerToAdd = pHeaderPairs.Values.Select(s => s.Header).ToArray();
            AddExcelRows("A2", 1, _headerToAdd.Length, _headerToAdd);
            SetHeaderStyle();
        }

        /// <summary>
        /// Set Header style as bold
        /// </summary>
        private void SetHeaderStyle() {
            __font = __range.Font;
            __font.Bold = true;
        }

        /// <summary>
        /// Method to add an excel rows
        /// </summary>
        /// <param name="startRange"></param>
        /// <param name="rowCount"></param>
        /// <param name="colCount"></param>
        /// <param name="values"></param>
        private void AddExcelRows(string startRange, int rowCount, int colCount, object values) {
            __range = __sheet.get_Range(startRange, __optionalValue);
            __range = __range.get_Resize(rowCount, colCount);
            __range.set_Value(__optionalValue, values);
        }

        /// <summary>
        /// Create Excel applicaiton parameters instances
        /// </summary>
        public void CreateExcelRef() {
            __excelApp = new Excel.Application();
            //try {
            //    int _screenCount = System.Windows.Forms.Screen.AllScreens.Count();
            //    if (_screenCount > 1) {
            //        var _mainScreen = System.Windows.Forms.Screen.AllScreens.Where(s => s.Primary).FirstOrDefault();
            //        if (_mainScreen != null) {
            //            __excelApp.Left = _mainScreen.WorkingArea.Left;
            //            __excelApp.Top = _mainScreen.WorkingArea.Top;
            //        }
            //    }

            //} catch (Exception _ex) {
            //    MessageBox.Show(_ex.Message + _ex.StackTrace);
            //}
            __books = (Excel.Workbooks)__excelApp.Workbooks;
            __book = (Excel._Workbook)(__books.Add(__optionalValue));
            __sheets = (Excel.Sheets)__book.Worksheets;
            __sheet = (Excel._Worksheet)(__sheets.get_Item(1));
        }

        /// <summary>
        /// Release unused COM objects
        /// </summary>
        /// <param name="obj"></param>
        private void ReleaseObject(object obj) {
            try {
                System.Runtime.InteropServices.Marshal.ReleaseComObject(obj);
                obj = null;
            } catch (Exception ex) {
                obj = null;
                MessageBox.Show(ex.Message.ToString());
            } finally {
                GC.Collect();
            }
        }
    }
}