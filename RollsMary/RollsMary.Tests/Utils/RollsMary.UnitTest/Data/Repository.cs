using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;

namespace RollsMary.UnitTest.Data {

    public class Repository {
        private static Dictionary<string, string> __connectionStrDict = new Dictionary<string, string>();
        private static string __testEnvironment = "";
        private static string __testDBName = "";
        //private static string __tableNameStr = "";
        //private static string __testFlowtableNameStr = "";
        //private static string __testFlowtableNameStr_CRM = "";
        //private static string _default_TestEnvironment = "UAT";
        //private static string _default_ConfigName = "";

        static Repository() {
            /** want to change connection config at runtime, but not work **/
            //if (_default_TestEnvironment == "LOCAL" || _default_TestEnvironment == "UAT") {
            //    _default_ConfigName = ((_default_TestEnvironment == "LOCAL") ? "DBConfigForAll.config" : "DBConfigForAllUAT.config");
            //    LoadConfiguration(_default_ConfigName);
            //}

            __testEnvironment = ConfigurationManager.AppSettings["TEST_ENVIRONMENT"];
            //__tableNameStr = ConfigurationManager.AppSettings["ROLLSMARY_UNIT_TEST_TABLE_NAME"];
            //__testFlowtableNameStr = ConfigurationManager.AppSettings["ROLLSMARY_TEST_FLOW_TABLE_NAME"];
            //__testFlowtableNameStr_CRM = ConfigurationManager.AppSettings["CRM_TEST_FLOW_TABLE_NAME"];

            UnitTest.Data.Repository.InitRepository("UNITTEST");
        }

        public static void InitRepository(string projectName) {
            if (!__connectionStrDict.ContainsKey(projectName)) {
                string _dbStrName = ConfigurationManager.AppSettings[projectName + "_CONNECTION_STR"];

                if (!string.IsNullOrEmpty(_dbStrName)) {
                    try {
                        __connectionStrDict.Add(projectName, ConfigurationManager.ConnectionStrings[_dbStrName].ConnectionString);
                    } catch (Exception ex) {
                        //Due to parallel run, no need to handle
                        System.Diagnostics.Debug.WriteLine("###InitRepository: " + ex.Message);
                    }
                }
            }
        }

        public static void LoadConfiguration(string pConfigFileName) {
            //string _configFileNameAndPath = "";
            //_configFileNameAndPath = ((pConfigFileName == "") ? "" : AppDomain.CurrentDomain.BaseDirectory) + pConfigFileName;

            ////Check for target config include file existance and read it to a string.
            //if (File.Exists(_configFileNameAndPath)) {
            //    string xml = string.Empty;
            //    using (FileStream fs = File.OpenRead(_configFileNameAndPath)) {
            //        fs.Position = 0;
            //        using (StreamReader sr = new StreamReader(fs)) {
            //            xml = sr.ReadToEnd();
            //        }
            //    }

            //    //Open current app config
            //    System.Configuration.Configuration config = ConfigurationManager.OpenExeConfiguration(ConfigurationUserLevel.None);
            //    //Grab custom config section based on current configSource value
            //    ConnectionStringsSection mcs = config.GetSection("connectionStrings") as ConnectionStringsSection;
            //    //Change configSource value to new target file
            //    mcs.SectionInformation.ConfigSource = pConfigFileName;
            //    //Persist changes (at this point original custom section object will overwrite the target)
            //    config.Save(ConfigurationSaveMode.Modified);
            //    //Overwrite duplicated original section on target with xml previously streamed
            //    mcs.SectionInformation.SetRawXml(xml);
            //    //Persist changes
            //    config.Save(ConfigurationSaveMode.Modified);
            //    //Refresh section
            //    ConfigurationManager.RefreshSection("connectionStrings");
            //}
        }

        public static string GetTestEnvironment {
            get { return __testEnvironment; }
            //set { __testEnvironment = value; }
        }

        public static List<TestCaseModel> GetUnitTestQueryList(string version, string module, string pDBName = "ROLLSMARY", string projectName = "UNITTEST") {
            //string _spName = (pDBName == "ROLLSMARY") ? "RollsmarySpq.GetUnitTest_Rm" : "CrmSpq.GetUnitTest_Crm";
            string _spName = "qaSpq.GetUnitTest";
            List<TestCaseModel> _rsltList = new List<TestCaseModel>();

            using (SqlConnection _sqlConn = new SqlConnection(__connectionStrDict[projectName])) {
                using (SqlCommand _sqlCmd = new SqlCommand(_spName, _sqlConn)) {
                    _sqlCmd.CommandType = CommandType.StoredProcedure;
                    _sqlCmd.Parameters.AddWithValue("@pProject", pDBName.ToLower());
                    _sqlCmd.Parameters.AddWithValue("@pEnvironment", __testEnvironment);
                    _sqlCmd.Parameters.AddWithValue("@pModule", module);
                    _sqlCmd.Parameters.AddWithValue("@pFunctionName", "");
                    _sqlCmd.Parameters.AddWithValue("@pType", "");

                    if (_sqlCmd.Connection.State != ConnectionState.Open)
                        _sqlCmd.Connection.Open();

                    DataTable _tbl = new DataTable();

                    using (SqlDataReader _reader = _sqlCmd.ExecuteReader()) {
                        _tbl.Load(_reader);
                        _rsltList = _tbl.DataTableToList<TestCaseModel>();
                    }
                }
            }

            return _rsltList;
        }

        public static List<TestStoreProcObjectInfo> GetStoredProcedureObjectInfo(string schema, string storedProcedureName, string projectName = "ROLLSMARY") {
            List<TestStoreProcObjectInfo> _rsltList = new List<TestStoreProcObjectInfo>();

            using (SqlConnection _sqlConn = new SqlConnection(__connectionStrDict[projectName])) {
                using (SqlCommand _sqlCmd = new SqlCommand()) {
                    _sqlCmd.Connection = _sqlConn;

                    if (_sqlCmd.Connection.State != ConnectionState.Open)
                        _sqlCmd.Connection.Open();

                    _sqlCmd.CommandType = CommandType.Text;
                    _sqlCmd.CommandText = @"SELECT  OBJECT_ID('" + schema + "." + storedProcedureName + @"') AS wOjectId;";

                    _sqlCmd.Notification = null;

                    DataTable _tbl = new DataTable();

                    using (SqlDataReader _reader = _sqlCmd.ExecuteReader()) {
                        _tbl.Load(_reader);
                        _rsltList = _tbl.DataTableToList<TestStoreProcObjectInfo>();
                    }
                }
            }

            return _rsltList;
        }

        public static List<ResultSetModel> GetStoredProcedureResultListStructure(string schema, string storedProcedureName, string projectName = "ROLLSMARY") {
            List<ResultSetModel> _rsltList = new List<ResultSetModel>();

            using (SqlConnection _sqlConn = new SqlConnection(__connectionStrDict[projectName])) {
                using (SqlCommand _sqlCmd = new SqlCommand()) {
                    _sqlCmd.Connection = _sqlConn;

                    if (_sqlCmd.Connection.State != ConnectionState.Open)
                        _sqlCmd.Connection.Open();

                    _sqlCmd.CommandType = CommandType.Text;
                    _sqlCmd.CommandText =
            @"SELECT  name AS wColumnName ,
system_type_name AS wTypeStr
FROM    sys.dm_exec_describe_first_result_set_for_object(OBJECT_ID('" + schema + "." + storedProcedureName + @"'),
                                             NULL); ";

                    _sqlCmd.Notification = null;

                    DataTable _tbl = new DataTable();

                    using (SqlDataReader _reader = _sqlCmd.ExecuteReader()) {
                        _tbl.Load(_reader);
                        _rsltList = _tbl.DataTableToList<ResultSetModel>();
                    }
                }
            }

            return _rsltList;
        }

        public static List<T> CheckData<T>(string type, Dictionary<string, object> paramDict, string projectName = "ROLLSMARY") where T : class, new() {
            List<T> _rsltList = new List<T>();

            using (SqlConnection _sqlConn = new SqlConnection(__connectionStrDict[projectName])) {
                using (SqlCommand _sqlCmd = new SqlCommand()) {
                    _sqlCmd.Connection = _sqlConn;

                    if (_sqlCmd.Connection.State != ConnectionState.Open)
                        _sqlCmd.Connection.Open();

                    string _condition = "";
                    string _prefix = " @";

                    foreach (var _param in paramDict) {
                        _condition += _prefix + _param.Key + "=" + ((_param.Value is string) ? "'" : "") + _param.Value.ToString() + ((_param.Value is string) ? "'" : "");
                        _prefix = " ,@ ";
                    }

                    _sqlCmd.CommandType = CommandType.Text;
                    _sqlCmd.CommandText = "EXEC util.Check" + type + _condition;
                    _sqlCmd.Notification = null;

                    DataTable _tbl = new DataTable();

                    using (SqlDataReader _reader = _sqlCmd.ExecuteReader()) {
                        _tbl.Load(_reader);
                        _rsltList = _tbl.DataTableToList<T>();
                    }
                }
            }

            return _rsltList;
        }

        public static List<FlowchartModel> GetFlowchartList(string type, string actionType, string version, string projectName = "ROLLSMARY") {
            List<FlowchartModel> _rsltList = new List<FlowchartModel>();

            using (SqlConnection _sqlConn = new SqlConnection(__connectionStrDict[projectName])) {
                using (SqlCommand _sqlCmd = new SqlCommand()) {
                    _sqlCmd.Connection = _sqlConn;

                    if (_sqlCmd.Connection.State != ConnectionState.Open)
                        _sqlCmd.Connection.Open();

                    _sqlCmd.CommandType = CommandType.Text;
                    _sqlCmd.CommandText =
            @"SELECT * FROM dbo.mFlowchart
WHERE (wType = '" + type + "'" +
            (type == "" ? " OR 1 = 1" : "") + @")
AND (wActionType = '" + actionType + "'" +
            (actionType == "" ? " OR 1 = 1" : "") + @")
AND (wVersion = '" + version + "'" +
            (version == "" ? " OR 1 = 1" : "") + @")
AND wStatus = 'A'";
                    _sqlCmd.Notification = null;

                    DataTable _tbl = new DataTable();

                    using (SqlDataReader _reader = _sqlCmd.ExecuteReader()) {
                        _tbl.Load(_reader);
                        _rsltList = _tbl.DataTableToList<FlowchartModel>();
                    }
                }
            }

            return _rsltList;
        }

        public static List<TestFlowCaseModel> GetFlowTestQueryList(string pDBName = "ROLLSMARY", string projectName = "UNITTEST") {
            //string _spName = (pDBName == "ROLLSMARY") ? "RollsmarySpq.GetFlowTest_Rm" : "CrmSpq.GetFlowTest_Crm";
            string _spName = "qaSpq.GetFlowTest";
            List<TestFlowCaseModel> _rsltList = new List<TestFlowCaseModel>();

            using (SqlConnection _sqlConn = new SqlConnection(__connectionStrDict[projectName])) {
                using (SqlCommand _sqlCmd = new SqlCommand(_spName, _sqlConn)) {
                    _sqlCmd.CommandType = CommandType.StoredProcedure;
                    _sqlCmd.Parameters.AddWithValue("@pProject", pDBName.ToLower());
                    _sqlCmd.Parameters.AddWithValue("@pEnvironment", __testEnvironment);
                    _sqlCmd.Parameters.AddWithValue("@pFeature", "");
                    _sqlCmd.Parameters.AddWithValue("@pProcessGrp", "");
                    if (_sqlCmd.Connection.State != ConnectionState.Open)
                        _sqlCmd.Connection.Open();

                    DataTable _tbl = new DataTable();

                    using (SqlDataReader _reader = _sqlCmd.ExecuteReader()) {
                        _tbl.Load(_reader);
                        _rsltList = _tbl.DataTableToList<TestFlowCaseModel>();
                    }
                }
            }

            return _rsltList;
        }
    }
}



