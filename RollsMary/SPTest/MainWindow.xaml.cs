using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using SPTest.Models;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Threading;
using System.Xml.Linq;

namespace SPTest {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class MainWindow : Window {
        private SqlConnection con = new SqlConnection(ConfigurationManager.ConnectionStrings["WcfLog"].ConnectionString);
        private string DateTimeStr;
        private string NewDBResult = string.Empty;
        private string CurrentDBResult = "N/A";
        private int LoopCount = 0;
        private int SPCount = 0;
        private string OldListName = string.Empty;
        private bool __isSelectedAllCase;
        private bool __isSelectedBothDB;

        public MainWindow() {
            InitializeComponent();
            CustomTestList.ItemsSource = new List<GetCustomTestListModel>();
            UpdateDataDict = new Dictionary<string, ObservableCollection<GetUnitTestModel>>();
        }

        public bool IsSelectedAllCase {
            get { return __isSelectedAllCase; }
            set {
                __isSelectedAllCase = value;
                CustomTestListInCase.ItemsSource = CustomTestListInCase.ItemsSource.Cast<GetCustomTestListModel>().Select(q => { q.wIsSelected = __isSelectedAllCase; return q; }).ToList();
            }
        }

        public bool IsSelectedBothDB {
            get { return __isSelectedBothDB; }
            set {
                __isSelectedBothDB = value;
                db1_border.Visibility = __isSelectedBothDB ? Visibility.Visible : Visibility.Collapsed;
            }
        }

        private void Run_Click(object sender, RoutedEventArgs e) {

            if (string.IsNullOrWhiteSpace(version.Text) || string.IsNullOrWhiteSpace(test_case.Text)) {
                MessageBox.Show("Please input Version & Test Case.");
                return;
            }

            if (string.IsNullOrWhiteSpace(db1_name.Text)) {
                MessageBox.Show("Please input New DB.");
                return;
            }

            run_btn.IsEnabled = false;
            clean_btn.IsEnabled = false;



            DateTimeStr = DateTime.Now.ToString("yyyyMMddHHmmss");

            //UpdateLogText.Text += (string.IsNullOrEmpty(UpdateLogText.Text) ? "" : "\r\n")
            //    + string.Format("Start: {0} | Version: {1} | Test Case: {2}", DateTime.Now.ToString(), version.Text, test_case.Text)
            //    + "\r\n --------------------------------------------------------------------------------------------- \r\n";

            //bool _rtn1 = true;
            //bool _rtn2 = true;

            con.Open();
            var r1 = GetTestList(db1_name.Text, version.Text, test_case.Text);
            var r2 = GetTestList(db2_name.Text, version.Text, test_case.Text);
            con.Close();

            UpdateData = new ObservableCollection<GetUnitTestModel>();
            UpdateList.ItemsSource = UpdateData;
            foreach (var item in r1) {
                UpdateData.Add(item);
            }
            foreach (var item in r2) {
                UpdateData.Add(item);
            }


            SPCount = UpdateData.Count;

            foreach (var item in UpdateData) {
                //Task.Run(() => Run(item));
                item.task = new Task(() => Run(item));
            }

            foreach (var item in UpdateData.Take(20)) {
                item.task.Start();
            }

            //_rtn1 = await Run(db1_name.Text, version.Text, test_case.Text, 'N'); // New

            //if (!string.IsNullOrWhiteSpace(db2_name.Text))
            //    _rtn2 = await Run(db2_name.Text, version.Text, test_case.Text, 'C'); // Current


            //if (_rtn1 == true && _rtn2 == true) {
            //    UpdateLogText.Text += "\r\n" + string.Format("New DB - {0} \r\n", NewDBResult) + string.Format("Current DB - {0} \r\n", CurrentDBResult) + "\r\n" + "Finish." + "\r\n";
            //} else {
            //    UpdateLogText.Text += "\r\n" + "Run Fail." + "\r\n";
            //}

            //UpdateLogText.ScrollToEnd();



            run_btn.IsEnabled = true;
            clean_btn.IsEnabled = true;
        }
        private async void Run_OBO_Click(object sender, RoutedEventArgs e) {

            if (string.IsNullOrWhiteSpace(version.Text) || string.IsNullOrWhiteSpace(test_case.Text)) {
                MessageBox.Show("Please input Version & Test Case.");
                return;
            }

            if (string.IsNullOrWhiteSpace(db1_name.Text)) {
                MessageBox.Show("Please input New DB.");
                return;
            }

            run_btn.IsEnabled = false;
            clean_btn.IsEnabled = false;



            DateTimeStr = DateTime.Now.ToString("yyyyMMddHHmmss");

            UpdateLogText.Text += (string.IsNullOrEmpty(UpdateLogText.Text) ? "" : "\r\n")
                + string.Format("Start: {0} | Version: {1} | Test Case: {2}", DateTime.Now.ToString(), version.Text, test_case.Text)
                + "\r\n --------------------------------------------------------------------------------------------- \r\n";

            bool _rtn1 = true;
            bool _rtn2 = true;

            con.Open();

            string _dummyValue = string.Empty;
            _rtn1 = await Run_OBO(db1_name.Text, version.Text, test_case.Text, 'N'); // New

            if (!string.IsNullOrWhiteSpace(db2_name.Text))
                _rtn2 = await Run_OBO(db2_name.Text, version.Text, test_case.Text, 'C'); // Current


            if (_rtn1 == true && _rtn2 == true) {
                UpdateLogText.Text += "\r\n" + string.Format("New DB - {0} \r\n", NewDBResult) + string.Format("Current DB - {0} \r\n", CurrentDBResult) + "\r\n" + "Finish." + "\r\n";
            } else {
                UpdateLogText.Text += "\r\n" + "Run Fail." + "\r\n";
            }


            con.Close();

            run_btn.IsEnabled = true;
            clean_btn.IsEnabled = true;
        }

        private void Clean_Click(object sender, RoutedEventArgs e) {
            UpdateLogText.Text = string.Empty;
            UpdateData = new ObservableCollection<GetUnitTestModel>();
        }

        public ObservableCollection<GetUnitTestModel> UpdateData;

        public Dictionary<string, ObservableCollection<GetUnitTestModel>> UpdateDataDict;

        private List<GetUnitTestModel> GetTestList(string dbname, string version, string test_case) {
            var _GetUnitTestModel = new List<GetUnitTestModel>();

            try {

                using (SqlCommand cmd = new SqlCommand("dbo.GetUnitTest", con)) {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@pDBName", dbname);
                    cmd.Parameters.AddWithValue("@pVersion", version);
                    cmd.Parameters.AddWithValue("@pTestCase", test_case);

                    var reader = cmd.ExecuteReader();

                    while (reader.Read()) {
                        var _m = new GetUnitTestModel();

                        _m.RowID = reader.IsDBNull(0) ? 0 : reader.GetFieldValue<long>(0);
                        _m.wTestRID = reader.IsDBNull(1) ? 0 : reader.GetFieldValue<long>(1);
                        _m.wParamRID = reader.IsDBNull(2) ? 0 : reader.GetFieldValue<long>(2);
                        _m.wVersion = reader.IsDBNull(3) ? null : reader.GetFieldValue<string>(3);
                        _m.wDBName = reader.IsDBNull(4) ? null : reader.GetFieldValue<string>(4);
                        _m.wSPName = reader.IsDBNull(5) ? null : reader.GetFieldValue<string>(5);
                        _m.wParams = reader.IsDBNull(6) ? null : reader.GetFieldValue<string>(6);
                        _m.wStartTime = reader.IsDBNull(7) ? null : reader.GetFieldValue<DateTime?>(7);
                        _m.wEndTime = reader.IsDBNull(8) ? null : reader.GetFieldValue<DateTime?>(8);
                        _m.wSpentTime = reader.IsDBNull(9) ? null : reader.GetFieldValue<TimeSpan?>(9);
                        _m.wResponse = reader.IsDBNull(10) ? null : reader.GetFieldValue<string>(10);
                        _m.wStatus = reader.IsDBNull(11) ? null : reader.GetFieldValue<Char?>(11);

                        _GetUnitTestModel.Add(_m);
                    }

                    reader.Close();
                }


            } catch {
                throw;
            }

            return _GetUnitTestModel;
        }

        private async Task<bool> Run(GetUnitTestModel pData, bool pIsCase = false, string pTableName = "", object pListView = null) {
            try {

                pData.wRemark = "Start...";

                if (pData.wParamRID != 0) {
                    try {
                        using (SqlConnection connection = new SqlConnection(ConfigurationManager.ConnectionStrings["WcfLog"].ConnectionString)) {
                            using (SqlCommand testcase = new SqlCommand("dbo.ExecuteTestCase", connection)) {
                                testcase.CommandTimeout = 0;
                                testcase.CommandType = CommandType.StoredProcedure;

                                testcase.Parameters.AddWithValue("@pDBName", pData.wDBName);
                                testcase.Parameters.AddWithValue("@pSPName", pData.wSPName);
                                testcase.Parameters.AddWithValue("@pParamStr", pData.wParams);

                                //var testcaseReader = testcase.ExecuteReader();

                                pData.wStartTime = DateTime.Now;
                                using (SqlDataAdapter da = new SqlDataAdapter(testcase)) {
                                    DataSet dataset = new DataSet();
                                    da.Fill(dataset);

                                    DataTable _xmlStr = new DataTable();
                                    if (dataset.Tables.Count > 0)
                                        _xmlStr = dataset.Tables[0];

                                    if (_xmlStr.Rows.Count < 10000) {
                                        pData.wResponse = JsonConvert.SerializeObject(_xmlStr);
                                    } else {
                                        pData.wResponse = JsonConvert.SerializeObject(_xmlStr.Rows.Cast<DataRow>().Take(10000));
                                        throw new Exception("Data To Large");
                                    }

                                }
                                pData.wEndTime = DateTime.Now;

                                pData.wSpentTime = pData.wEndTime - pData.wStartTime;
                                pData.wStatus = 'S';
                            }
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

                await System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Send,
                    (ThreadStart)delegate () {
                        LoopCount++;
                        txtLoopCount.Text = LoopCount.ToString() + " / " + SPCount.ToString();
                        Reset(pIsCase, pTableName, pListView);
                        if (!pIsCase) {
                            SaveData();

                            if (UpdateData.Where(q => q.task.Status == TaskStatus.Created).Count() > 0) {
                                UpdateData.Where(q => q.task.Status == TaskStatus.Created).FirstOrDefault().task.Start();
                            }
                        }
                    }
                );
            }

            return false;
        }

        private void Reset(bool pIsCase = false, string pTableName = "", object pListView = null) {
            if (!pIsCase) {
                UpdateList.ItemsSource = null;
                UpdateList.ItemsSource = UpdateData.Select(s => new { s.wDBName, s.RowID, s.wSPName, s.wStartTime, s.wEndTime, s.wStatus, s.wRemark });
            } else if (pListView != null && pListView is ListView) {
                (pListView as ListView).ItemsSource = null;
                (pListView as ListView).ItemsSource = UpdateDataDict[pTableName];
            }
        }

        private void SaveData() {
            if (!(UpdateData.Where(q => q.wStatus == null).Count() > 0)) {
                SaveData(UpdateData.Where(q => q.wDBName == db1_name.Text).ToList(), 'N');
                SaveData(UpdateData.Where(q => q.wDBName == db2_name.Text).ToList(), 'C');

                MessageBox.Show("Test Finish");
            }
        }

        private void SaveData(List<GetUnitTestModel> pData, char tbl) {
            try {

                XElement pXML = null;
                string _pXMLStr = Transform.ToXML<GetUnitTestModel>(pData).InnerXml;
                pXML = XElement.Parse(_pXMLStr);

                var _json = JsonConvert.SerializeObject(pData);

                //Create the SqlCommand object
                using (SqlConnection connectionSave = new SqlConnection(ConfigurationManager.ConnectionStrings["WcfLog"].ConnectionString)) {
                    connectionSave.Open();
                    using (SqlCommand setCmd = new SqlCommand("dbo.SetTestResult", connectionSave)) {
                        //Specify that the SqlCommand is a stored procedure
                        setCmd.CommandTimeout = 3600;
                        setCmd.CommandType = CommandType.StoredProcedure;

                        //Add the input parameters to the command object
                        //SqlParameter _xml = new SqlParameter("@pXML", SqlDbType.Xml);
                        //_xml.Value = pXML.ToString();
                        //setCmd.Parameters.Add(_xml);
                        setCmd.Parameters.AddWithValue("@pJson", _json);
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

                        if (tbl == 'N')
                            NewDBResult = string.Format("Total: {2}; Success: {0}; Fail: {1}",
                                pData.FindAll(m => m.wStatus == 'S').Count,
                                pData.FindAll(m => m.wStatus == 'F').Count,
                                pData.Count);
                        if (tbl == 'C')
                            CurrentDBResult = string.Format("Total: {2}; Success: {0}; Fail: {1}",
                                pData.FindAll(m => m.wStatus == 'S').Count,
                                pData.FindAll(m => m.wStatus == 'F').Count,
                                pData.Count);

                        //Retrieve the value of the output parameter
                        //return (int)errCode.Value == 0;
                    }
                    connectionSave.Close();
                }

            } catch (Exception _ex) {
                //UpdateLogText.Text += "\r\n" + "db error: " + _ex.Message;
                MessageBox.Show("Save Error" + _ex);
            }
        }

        private async Task<bool> Run_OBO(string dbname, string version = "", string test_case = "", char tbl = 'C', bool pIsCase = false, bool pIsNewSP = false, object pTextBox = null) {
            try {
                int _cnt = 0;
                int _idx = 1;
                int _errorCode = 0;
                string _running_status = string.Empty;
                List<GetCustomTestCaseModel> _lstTestCase;
                List<GetUnitTestModel> _GetUnitTestModel = new List<GetUnitTestModel>();

                if (!pIsCase) {
                    _GetUnitTestModel = await Task.Run(() =>
                        GetTestList(dbname, version, test_case)
                    );
                } else {
                    _lstTestCase = GetCustomTestCase(test_case);
                    _lstTestCase.ForEach(q => {
                        _GetUnitTestModel.Add(new GetUnitTestModel() {
                            RowID = q.RowID ?? 0,
                            wTestRID = q.RowID ?? 0,
                            wParamRID = q.RowID ?? 0,
                            wVersion = string.Empty,
                            wDBName = db2_name.Text,
                            wSPName = pIsNewSP ? q.wNewSPName : q.wSPName,
                            wParams = q.wParams,
                            wStartTime = null,
                            wEndTime = null,
                            wSpentTime = null,
                            wResponse = null,
                            wStatus = null,
                            wRemark = null,
                            task = null
                        });
                    });
                    con.Open();
                }

                _cnt = _GetUnitTestModel.Count;

                foreach (var _t in _GetUnitTestModel) {
                    _running_status = string.Format(" ({0}/{1})", _idx++, _cnt);
                    if (!pIsCase) {
                        UpdateLogText.Text += _t.wDBName + " - " + _t.wSPName + _running_status;
                    } else {
                        (pTextBox as TextBox).Text += _t.wDBName + " - " + _t.wSPName + _running_status;
                    }

                    if (_t.wParamRID != 0) {
                        try {
                            await Task.Run(() => {
                                using (SqlCommand testcase = new SqlCommand("dbo.ExecuteTestCase", con)) {
                                    testcase.CommandTimeout = 3600;
                                    testcase.CommandType = CommandType.StoredProcedure;

                                    testcase.Parameters.AddWithValue("@pDBName", _t.wDBName);
                                    testcase.Parameters.AddWithValue("@pSPName", _t.wSPName);
                                    testcase.Parameters.AddWithValue("@pParamStr", _t.wParams);

                                    //var testcaseReader = testcase.ExecuteReader();

                                    _t.wStartTime = DateTime.Now;
                                    using (SqlDataAdapter da = new SqlDataAdapter(testcase)) {
                                        DataSet dataset = new DataSet();
                                        da.Fill(dataset);

                                        DataTable _xmlStr = new DataTable();
                                        if (dataset.Tables.Count > 0)
                                            _xmlStr = dataset.Tables[0];

                                        _t.wResponse = JsonConvert.SerializeObject(_xmlStr);
                                    }
                                    _t.wEndTime = DateTime.Now;

                                    _t.wSpentTime = _t.wEndTime - _t.wStartTime;
                                    _t.wStatus = 'S';
                                }
                            });

                            if (!pIsCase) {
                                UpdateLogText.Text += " - Success" + "\r\n";
                            } else {
                                (pTextBox as TextBox).Text += " - Success" + "\r\n";
                            }

                        } catch (Exception _ex) {
                            _t.wResponse = _ex.Message;
                            _t.wStatus = 'F';
                            if (!pIsCase) {
                                UpdateLogText.Text += " - Fail - " + _t.wResponse + "\r\n";
                            } else {
                                (pTextBox as TextBox).Text += " - Fail - " + _t.wResponse + "\r\n";
                            }
                        }
                    } else {
                        _t.wResponse = "No Params";
                        _t.wStatus = 'F';
                        if (!pIsCase) {
                            UpdateLogText.Text += " - Fail - No Params" + "\r\n";
                        } else {
                            (pTextBox as TextBox).Text += " - Fail - No Params" + "\r\n";
                        }
                    }

                    //UpdateLogText.ScrollToEnd();

                }

                XElement pXML = null;
                string _pXMLStr = Transform.ToXML<GetUnitTestModel>(_GetUnitTestModel).InnerXml;
                pXML = XElement.Parse(_pXMLStr);

                var _json = JsonConvert.SerializeObject(_GetUnitTestModel);

                //Create the SqlCommand object
                using (SqlCommand setCmd = new SqlCommand("dbo.SetTestResult", con)) {
                    //Specify that the SqlCommand is a stored procedure
                    setCmd.CommandTimeout = 3600;
                    setCmd.CommandType = CommandType.StoredProcedure;

                    //Add the input parameters to the command object
                    //SqlParameter _xml = new SqlParameter("@pXML", SqlDbType.Xml);
                    //_xml.Value = pXML.ToString();
                    //setCmd.Parameters.Add(_xml);
                    setCmd.Parameters.AddWithValue("@pJson", _json);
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

                    if (tbl == 'N') {
                        NewDBResult = string.Format("Total: {2}; Success: {0}; Fail: {1}",
                            _GetUnitTestModel.FindAll(m => m.wStatus == 'S').Count,
                            _GetUnitTestModel.FindAll(m => m.wStatus == 'F').Count,
                            _GetUnitTestModel.Count);
                    } else if (tbl == 'C') {
                        CurrentDBResult = string.Format("Total: {2}; Success: {0}; Fail: {1}",
                            _GetUnitTestModel.FindAll(m => m.wStatus == 'S').Count,
                            _GetUnitTestModel.FindAll(m => m.wStatus == 'F').Count,
                            _GetUnitTestModel.Count);
                    }

                    //Retrieve the value of the output parameter
                    _errorCode = (int)errCode.Value;
                }

                if (pIsCase && con.State == ConnectionState.Open) {
                    con.Close();
                }

                return _errorCode == 0;
            } catch (Exception _ex) {
                if (!pIsCase) {
                    UpdateLogText.Text += "\r\n" + "db error: " + _ex.Message;
                } else {
                    (pTextBox as TextBox).Text += "\r\n" + "db error: " + _ex.Message;
                }
            } finally {
                if (pIsCase && con.State == ConnectionState.Open) {
                    con.Close();
                }
            }

            return false;
        }

        private void UpdateLogText_TextChanged(object sender, System.Windows.Controls.TextChangedEventArgs e) {
            UpdateLogText.Focus();
            UpdateLogText.CaretIndex = UpdateLogText.Text.Length;
            UpdateLogText.ScrollToEnd();
        }

        private void Search_List_Click(object sender, RoutedEventArgs e) {
            search_list_btn.IsEnabled = false;
            save_list_btn.IsEnabled = false;

            if (string.IsNullOrEmpty(list_name.Text) || string.IsNullOrWhiteSpace(list_name.Text)) {
                MessageBox.Show("Please input List Name.");
                return;
            } else {
                CustomTestList.ItemsSource = GetCustomTestList(list_name.Text);

                OldListName = list_name.Text;
            }

            search_list_btn.IsEnabled = true;
            save_list_btn.IsEnabled = true;
        }

        private void Save_List_Click(object sender, RoutedEventArgs e) {
            search_list_btn.IsEnabled = false;
            save_list_btn.IsEnabled = false;

            if (string.IsNullOrEmpty(list_name.Text) || string.IsNullOrWhiteSpace(list_name.Text)) {
                MessageBox.Show("Please input List Name.");
                return;
            } else {
                List<GetCustomTestListModel> _lstCustomTestList = CustomTestList.ItemsSource.Cast<GetCustomTestListModel>().ToList();

                _lstCustomTestList.Select(q => {
                    q.RowID = (OldListName != list_name.Text) ? 0 : q.RowID ?? 0;
                    q.wListName = list_name.Text;
                    q.RecordState = (q.RowID == null || q.RowID == 0 || OldListName != list_name.Text) ? 'I' : 'U';
                    return q;
                }).ToList();

                if (_lstCustomTestList != null && _lstCustomTestList.Count() > 0) {
                    SetCustomTestList(_lstCustomTestList);
                    CustomTestList.ItemsSource = GetCustomTestList(list_name.Text);
                    OldListName = list_name.Text;
                }
            }

            search_list_btn.IsEnabled = true;
            save_list_btn.IsEnabled = true;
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
            } catch (Exception) {
                throw;
            }

            return _rtn;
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
            } catch (Exception) {
                throw;
            }
        }

        private void Search_List_In_Case_Click(object sender, RoutedEventArgs e) {
            search_list_in_case_btn.IsEnabled = false;
            save_case_in_case_btn.IsEnabled = false;

            if (string.IsNullOrEmpty(list_name_in_case.Text) || string.IsNullOrWhiteSpace(list_name_in_case.Text)) {
                MessageBox.Show("Please input List Name in Tab Case.");
                return;
            } else {
                List<GetCustomTestListModel> _lst = GetCustomTestList(list_name_in_case.Text);
                _lst.Select(q => { q.wIsSelected = false; return q; }).ToList();

                CustomTestListInCase.ItemsSource = _lst;
            }

            search_list_in_case_btn.IsEnabled = true;
            save_case_in_case_btn.IsEnabled = true;
        }

        private void Save_Case_In_Case_Click(object sender, RoutedEventArgs e) {
            List<GetCustomTestListModel> _lst = new List<GetCustomTestListModel>();
            List<SetCustomTestCaseModel> _lstCase = new List<SetCustomTestCaseModel>();
            int _noParams = 0;

            CaseResultStack.Visibility = Visibility.Collapsed;
            if (string.IsNullOrEmpty(case_name_in_case.Text) || string.IsNullOrWhiteSpace(case_name_in_case.Text)) {
                MessageBox.Show("Please input Case Name in Tab Case.");
                return;
            } else if (string.IsNullOrEmpty(no_param_in_case.Text) || !int.TryParse(no_param_in_case.Text, out _noParams)) {
                MessageBox.Show("Please input a valid number in Number of parameter.");
                return;
            } else {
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
            } catch (Exception) {
                throw;
            }
        }

        private List<GetCustomTestCaseModel> GetCustomTestCase(string pCaseName) {
            List<GetCustomTestCaseModel> _rtn = new List<GetCustomTestCaseModel>();

            try {
                con.Open();
                using (SqlCommand cmd = new SqlCommand("dbo.GetCustomTestCase", con)) {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@pCaseName", pCaseName);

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
            } catch (Exception) {
                throw;
            }

            return _rtn;
        }

        private async void Run_Case_OBO_Click(object sender, RoutedEventArgs e) {
            int _savePerRow = 0;
            bool _isBothDB = both_case_db.IsChecked ?? false;
            bool _isDB1NewSP = db1_new_sp.IsChecked ?? false;
            bool _isDB2NewSP = db2_new_sp.IsChecked ?? false;
            string _tableName = string.Empty;
            string _logContent = string.Empty;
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

            if (string.IsNullOrEmpty(db1_name.Text) || string.IsNullOrWhiteSpace(db1_name.Text)) {
                MessageBox.Show("Please input New DB.");
                return;
            }

            if (string.IsNullOrEmpty(db2_name.Text) || string.IsNullOrWhiteSpace(db2_name.Text)) {
                MessageBox.Show("Please input Current DB.");
                return;
            }

            run_btn.IsEnabled = false;
            run_OBO_btn.IsEnabled = false;
            clean_btn.IsEnabled = false;
            run_case.IsEnabled = false;
            run_case_obo.IsEnabled = false;

            _logContent += (string.IsNullOrEmpty(_logContent) ? "" : "\r\n")
                + string.Format("Start: {0} | Case Name: {1} | Save Per Row: {2} | Current DB Name: {3}", DateTime.Now.ToString(), case_name_in_run.Text, save_row.Text, db2_name.Text)
                + ((_isBothDB) ? string.Format(" | New DB Name: {0}", db1_name.Text) : string.Empty)
                + "\r\n --------------------------------------------------------------------------------------------- \r\n";

            DateTimeStr = DateTime.Now.ToString("yyyyMMddHHmmss");
            _tableName = "dbo.eCurrentDBResult_" + DateTimeStr.ToString();
            if (_isBothDB) {
                _tableName += ", dbo.eNewDBResult_" + DateTimeStr.ToString();
            }
            var _itemTextBox = AddNewCaseTab(_tableName, true);

            if (_itemTextBox != null && _itemTextBox is TextBox) {
                (_itemTextBox as TextBox).Text += _logContent;

                _rtn1 = await Run_OBO(db2_name.Text, test_case: case_name_in_run.Text, tbl: 'C', pIsCase: true, pIsNewSP: _isDB2NewSP, pTextBox: _itemTextBox);

                if (_isBothDB) {
                    _rtn2 = await Run_OBO(db1_name.Text, test_case: case_name_in_run.Text, tbl: 'N', pIsCase: true, pIsNewSP: _isDB1NewSP, pTextBox: _itemTextBox);
                }

                if (_rtn1 == true && _rtn2 == true) {
                    (_itemTextBox as TextBox).Text += "\r\n" + string.Format("New DB - {0} \r\n", NewDBResult) + string.Format("Current DB - {0} \r\n", CurrentDBResult) + "\r\n" + "Finish." + "\r\n";
                } else {
                    (_itemTextBox as TextBox).Text += "\r\n" + "Run Fail." + "\r\n";
                }
            }

            run_btn.IsEnabled = true;
            run_OBO_btn.IsEnabled = true;
            clean_btn.IsEnabled = true;
            run_case.IsEnabled = true;
            run_case_obo.IsEnabled = true;
        }

        private async void Run_Case_Click(object sender, RoutedEventArgs e) {
            int _savePerRow = 0;
            bool _isBothDB = both_case_db.IsChecked ?? false;
            bool _isDB1NewSP = db1_new_sp.IsChecked ?? false;
            bool _isDB2NewSP = db2_new_sp.IsChecked ?? false;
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

            if (string.IsNullOrEmpty(db1_name.Text) || string.IsNullOrWhiteSpace(db1_name.Text)) {
                MessageBox.Show("Please input New DB.");
                return;
            }

            if (string.IsNullOrEmpty(db2_name.Text) || string.IsNullOrWhiteSpace(db2_name.Text)) {
                MessageBox.Show("Please input Current DB.");
                return;
            }


            run_btn.IsEnabled = false;
            run_OBO_btn.IsEnabled = false;
            clean_btn.IsEnabled = false;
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
                    wDBName = db2_name.Text,
                    wSPName = _isDB2NewSP ? q.wNewSPName : q.wSPName,
                    wParams = q.wParams,
                    wStartTime = null,
                    wEndTime = null,
                    wSpentTime = null,
                    wResponse = null,
                    wStatus = null,
                    wRemark = null,
                    task = null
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
                        wDBName = db1_name.Text,
                        wSPName = _isDB1NewSP ? q.wNewSPName : q.wSPName,
                        wParams = q.wParams,
                        wStartTime = null,
                        wEndTime = null,
                        wSpentTime = null,
                        wResponse = null,
                        wStatus = null,
                        wRemark = null,
                        task = null
                    });
                });
                _tableName += ", dbo.eNewDBResult_" + DateTimeStr.ToString();
            }

            UpdateDataDict.Add(_tableName, _update_list);

            //System.Windows.Application.Current.Dispatcher.Invoke(delegate () { AddNewCaseTab(_tableName, false); });
            var _itemListView = AddNewCaseTab(_tableName, false);
            await Task.Delay(1000);

            if (_itemListView != null && _itemListView is ListView && UpdateDataDict[_tableName] != null && UpdateDataDict[_tableName].Count() > 0) {
                LoopCount = 0;
                SPCount = UpdateDataDict[_tableName].Count;
                txtLoopCount.Text = LoopCount.ToString() + " / " + SPCount.ToString();

                foreach (var item in UpdateDataDict[_tableName]) {
                    if (_loopCount >= _savePerRow) {
                        Task.WaitAll(_lstTestCaseToSave.Select(q => q.task).ToArray());
                        SaveDataByCase(_lstTestCaseToSave);
                        _lstTestCaseToSave.Clear();
                        _loopCount = 0;
                    }

                    item.task = new Task(async () => { await Run(item, true, _tableName, _itemListView); });
                    item.task.Start();
                    _lstTestCaseToSave.Add(item);
                    _loopCount++;
                }

                Task.WaitAll(_lstTestCaseToSave.Select(q => q.task).ToArray());
                SaveDataByCase(_lstTestCaseToSave);
                _lstTestCaseToSave.Clear();
                _loopCount = 0;
            }

            if (UpdateDataDict[_tableName].All(q => q.wStatus != null)) {
                MessageBox.Show("Test Finish");
            }

            run_btn.IsEnabled = true;
            run_OBO_btn.IsEnabled = true;
            clean_btn.IsEnabled = true;
            run_case.IsEnabled = true;
            run_case_obo.IsEnabled = true;
        }

        private object AddNewCaseTab(string pTableName, bool pIsOneByOne) {
            ListView _itemListView;
            TextBox _itemTextBox;
            if (!pIsOneByOne) {
                GridView _gdView = new GridView();
                _gdView.Columns.Add(new GridViewColumn() { Width = 150, DisplayMemberBinding = new Binding("wDBName"), Header = "DBName" });
                _gdView.Columns.Add(new GridViewColumn() { Width = 50, DisplayMemberBinding = new Binding("RowID"), Header = "RowID" });
                _gdView.Columns.Add(new GridViewColumn() { Width = 250, DisplayMemberBinding = new Binding("wSPName"), Header = "wSPName" });
                _gdView.Columns.Add(new GridViewColumn() { Width = 150, DisplayMemberBinding = new Binding("wStartTime"), Header = "wStartTime" });
                _gdView.Columns.Add(new GridViewColumn() { Width = 150, DisplayMemberBinding = new Binding("wEndTime"), Header = "wEndTime" });
                _gdView.Columns.Add(new GridViewColumn() { Width = 50, DisplayMemberBinding = new Binding("wStatus"), Header = "wStatus" });
                _gdView.Columns.Add(new GridViewColumn() { Width = 400, DisplayMemberBinding = new Binding("wRemark"), Header = "wRemark" });

                Setter _bgF = new Setter() { Property = ListViewItem.BackgroundProperty, Value = System.Windows.Media.Brushes.LightPink };
                Setter _bgS = new Setter() { Property = ListViewItem.BackgroundProperty, Value = System.Windows.Media.Brushes.LightGreen };
                DataTrigger _trgF = new DataTrigger() { Binding = new Binding("wStatus"), Value = "F" };
                DataTrigger _trgS = new DataTrigger() { Binding = new Binding("wStatus"), Value = "S" };
                _trgF.Setters.Add(_bgF);
                _trgS.Setters.Add(_bgS);
                Style _style = new Style(typeof(ListViewItem));
                _style.Triggers.Add(_trgF);
                _style.Triggers.Add(_trgS);

                _itemListView = new ListView() {
                    MaxHeight = 600,
                    View = _gdView,
                    ItemsSource = UpdateDataDict[pTableName],
                    ItemContainerStyle = _style
                };

                tab_control_run.Items.Add(new TabItem() {
                    Content = _itemListView,
                    Header = pTableName
                });
                return _itemListView;
            } else {
                StackPanel _stackPanel = new StackPanel() { Margin = new Thickness(5) };
                _itemTextBox = new TextBox() { Height = 600, IsReadOnly = true, HorizontalScrollBarVisibility = ScrollBarVisibility.Auto, VerticalScrollBarVisibility = ScrollBarVisibility.Auto, TextWrapping = TextWrapping.WrapWithOverflow };
                _stackPanel.Children.Add(_itemTextBox);
                tab_control_run.Items.Add(new TabItem() {
                    Content = new ScrollViewer() {
                        VerticalScrollBarVisibility = ScrollBarVisibility.Auto,
                        Content = _stackPanel
                    },
                    Header = pTableName
                });
                return _itemTextBox;
            }
        }

        private void SaveDataByCase(List<GetUnitTestModel> pList) {
            if (!(pList.Where(q => q.wStatus == null).Count() > 0)) {
                SaveData(pList.Where(q => q.wDBName == db1_name.Text).ToList(), 'N');
                SaveData(pList.Where(q => q.wDBName == db2_name.Text).ToList(), 'C');
            }
        }
    }
}
