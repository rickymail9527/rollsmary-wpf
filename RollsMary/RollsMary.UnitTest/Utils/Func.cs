using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Text;

namespace RollsMary.UnitTest {
    public static class Func {

        public static List<T> DataTableToList<T>(this DataTable table) where T : class, new() {
            try {
                List<T> list = new List<T>();

                foreach (var row in table.AsEnumerable()) {
                    T obj = new T();

                    foreach (var prop in obj.GetType().GetProperties()) {
                        try {
                            PropertyInfo propertyInfo = obj.GetType().GetProperty(prop.Name);

                            Type _t = Nullable.GetUnderlyingType(propertyInfo.PropertyType) ?? propertyInfo.PropertyType;

                            if (row.Table.Columns.Contains(prop.Name)) {
                                object _safeValue = (row[prop.Name] == DBNull.Value) ? null : Convert.ChangeType(row[prop.Name], _t);
                                propertyInfo.SetValue(obj, _safeValue, null);
                            }
                        } catch {
                            continue;
                        }
                    }

                    list.Add(obj);
                }

                return list;
            } catch {
                return null;
            }
        }

        public static void UpdateDebugFlowSteps(string currStep, FLOW_STEP_TYPE currStepType, string flowchart, string resultCode, string resultMsg) {
            //Write step only in debug mode
            if (!System.Diagnostics.Debugger.IsAttached)
                return;

            try {
                string _path = AppDomain.CurrentDomain.BaseDirectory + "Results";
                bool _newDirectory = !Directory.Exists(_path);

                if (_newDirectory)
                    Directory.CreateDirectory(_path);

                string _allText = File.ReadAllText(_path + "\\TestSteps.txt");
                _allText = _allText.Replace("</div>", "");
                File.WriteAllText(_path + "\\TestSteps.txt", _allText);

                using (StreamWriter _streamWriter = new StreamWriter(_path + "\\TestSteps.txt", currStepType != FLOW_STEP_TYPE.BEGIN)) {
                    _streamWriter.Flush();

                    if (_streamWriter.BaseStream.Length == 0) {
                        if (!string.IsNullOrEmpty(flowchart))
                            _streamWriter.WriteLine(flowchart);
                        else {
                            _streamWriter.WriteLine("<div class=\"mermaid\">");
                            _streamWriter.WriteLine("graph TD");
                        }
                    }

                    //Update flowchart steps
                    string _route = "style " + currStep + " "
                        + (resultCode == "0" ? Constant.NODE_STYLE_SUCCESS : Constant.NODE_STYLE_FAILED);

                    _streamWriter.WriteLine(_route);

                    if (resultCode != "0") {
                        if (resultMsg != null) {
                            resultMsg = resultMsg.Replace("\"", "");
                            _streamWriter.WriteLine("error_case>" + resultCode + ": " + resultMsg + "]-.->" + currStep);

                            _streamWriter.WriteLine("style error_case " + Constant.NODE_ERROR_MSG);
                        }
                    }

                    _streamWriter.WriteLine("</div>");
                }
            } catch (Exception ex) {
            }
        }

        public static void WriteCurrentDebugFlowSteps(string preStep, string currStep, FLOW_STEP_TYPE preStepType, FLOW_STEP_TYPE currStepType) {
            //Write step only in debug mode
            if (!System.Diagnostics.Debugger.IsAttached)
                return;

            try {
                string _path = AppDomain.CurrentDomain.BaseDirectory + "Results";
                bool _newDirectory = !Directory.Exists(_path);

                if (_newDirectory)
                    Directory.CreateDirectory(_path);

                string _allText = File.ReadAllText(_path + "\\TestSteps.txt");
                _allText = _allText.Replace("</div>", "");
                File.WriteAllText(_path + "\\TestSteps.txt", _allText);

                using (StreamWriter _streamWriter = new StreamWriter(_path + "\\TestSteps.txt", currStepType != FLOW_STEP_TYPE.BEGIN)) {
                    if (_streamWriter.BaseStream.Length == 0) {
                        _streamWriter.WriteLine("<div class=\"mermaid\">");
                        _streamWriter.WriteLine("graph TD");
                    }

                    string _route = preStep + ((preStepType == FLOW_STEP_TYPE.BEGIN || preStepType == FLOW_STEP_TYPE.END) ? "(" : (preStepType == FLOW_STEP_TYPE.DECISION) ? "{" : "[")
                    + preStep
                    + ((preStepType == FLOW_STEP_TYPE.BEGIN || preStepType == FLOW_STEP_TYPE.END) ? ")" : (preStepType == FLOW_STEP_TYPE.DECISION) ? "}" : "]")
                    + "-->"
                    + currStep + ((currStepType == FLOW_STEP_TYPE.BEGIN || currStepType == FLOW_STEP_TYPE.END) ? "(" : (currStepType == FLOW_STEP_TYPE.DECISION) ? "{" : "[")
                    + currStep
                    + ((currStepType == FLOW_STEP_TYPE.BEGIN || currStepType == FLOW_STEP_TYPE.END) ? ")" : (currStepType == FLOW_STEP_TYPE.DECISION) ? "}" : "]");

                    _streamWriter.WriteLine(_route);

                    _streamWriter.WriteLine("</div>");
                }
            } catch (Exception ex) {
            }
        }

        public static Dictionary<string, Type> GetModelTypeStringList(Type type) {
            Dictionary<string, Type> _rtnDict = new Dictionary<string, Type>();
            PropertyInfo[] _properties = type.GetProperties();

            foreach (PropertyInfo _pi in _properties) {
                _rtnDict.Add(_pi.Name, _pi.PropertyType);
            }

            return _rtnDict;
        }

        public static List<string> CompareTypeToStoredProcedureResultSet(Dictionary<string, Type> typeDict, List<ResultSetModel> resultSetDataTable, List<string> ignoredColumnName) {
            // Compare sp return column with C# result class (eg. sp have 5 column and result class have 3 column)
            List<string> _resultSetColList = resultSetDataTable.Select(s => s.wColumnName).ToList();
            List<string> _mismatchColList = typeDict.Keys.Select(s => s).Where(w => !_resultSetColList.Contains(w) && !ignoredColumnName.Contains(w)).ToList();

            return _mismatchColList;
        }

        public static TestResultDtlModel GetTestResultObject(string sTestBatchID, DateTime dtStart, DateTime dtEnd, long iDuration, string sClassName, string sFunctionName, int iTestCaseSeqNo, string sInputJson,
                                                                string sOutputJson, string sTestResult, string sTestResultMessage, long? sTestRID = null) {
            TestResultDtlModel testresult = new TestResultDtlModel() {
                wDuration = iDuration,
                wTestBatchID = sTestBatchID,
                wTestRID = sTestRID,
                wTestStartTime = dtStart,
                wTestEndTime = dtEnd,
                wClassName = sClassName,
                wFunctionName = sFunctionName,
                wTestCaseSeqNo = iTestCaseSeqNo,
                wInputJson = sInputJson,
                wResultJson = sOutputJson,
                wTestResult = sTestResult,
                wTestResultMessage = sTestResultMessage

            };

            return testresult;

        }

        public static void SaveTestResult(DateTime dtTestStartTime, List<TestResultDtlModel> listTestResult, int iPassCount, int iFailCount, string sConnectionString, string testProcessID = "") {
            if (listTestResult.Count == 0) {
                return;
            }
            StringBuilder sbOutput = new StringBuilder();
            string sUserName = Environment.UserName;
            string sMachineName = Environment.MachineName;
            string sIPAddress = GetLocalIPAddress();
            string dtNow = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");

            string sSQLInsertTest = " INSERT INTO [UnitTest].[dbo].[UnitTestResult] ";
            sSQLInsertTest += "([wTestProcessID]";
            sSQLInsertTest += ",[wTestBatchID]";
            sSQLInsertTest += ",[wTestingEnvironment]";
            sSQLInsertTest += ",[wTestStartDt]";
            sSQLInsertTest += ",[wClassName]";
            sSQLInsertTest += ",[wPassCount]";
            sSQLInsertTest += ",[wFailCount]";
            sSQLInsertTest += ",[wCrtDt]";
            sSQLInsertTest += ",[wCrtBy]";
            sSQLInsertTest += ",[wUpdDt]";
            sSQLInsertTest += ",[wUpdBy]";
            sSQLInsertTest += ",[wTestMachineName]";
            sSQLInsertTest += ",[wTestMachineIP]) ";
            sSQLInsertTest += " VALUES('" + testProcessID + "',";
            sSQLInsertTest += "'" + listTestResult[0].wTestBatchID + "',";
            sSQLInsertTest += "'UAT',";
            sSQLInsertTest += "'" + dtTestStartTime.ToString("yyyy-MM-dd HH:mm:ss") + "',";
            sSQLInsertTest += "'" + listTestResult[0].wClassName + "',";
            sSQLInsertTest += "'" + iPassCount.ToString() + "' , ";
            sSQLInsertTest += "'" + iFailCount.ToString() + "' , ";
            sSQLInsertTest += "'" + dtNow + "' , ";
            sSQLInsertTest += "'" + sUserName + "' , ";
            sSQLInsertTest += "'" + dtNow + "' , ";
            sSQLInsertTest += "'" + sUserName + "' ,";
            sSQLInsertTest += "'" + sMachineName + "' , ";
            sSQLInsertTest += "'" + sIPAddress + "'";
            sSQLInsertTest += ")";
            sbOutput.AppendLine(sSQLInsertTest);


            for (int i = 0; i < listTestResult.Count; i++) {
                string sSQLInsertTestDtl = "INSERT INTO [UnitTest].[dbo].[UnitTestResultDtl] ";

                sSQLInsertTestDtl += "([wTestBatchID] ";
                sSQLInsertTestDtl += ",[wClassName] ";
                sSQLInsertTestDtl += ",[wFunctionName] ";
                sSQLInsertTestDtl += ",[wTestSeqNo] ";
                sSQLInsertTestDtl += ",[wTestRID] ";
                sSQLInsertTestDtl += ",[wTestStartDt] ";
                sSQLInsertTestDtl += ",[wTestEndDt] ";
                sSQLInsertTestDtl += ",[wDuration] ";
                sSQLInsertTestDtl += ",[wInputJSON] ";
                sSQLInsertTestDtl += ",[wResultJson] ";
                sSQLInsertTestDtl += ",[wTestResult] ";
                sSQLInsertTestDtl += ",[wTestResultMessage] ";
                sSQLInsertTestDtl += ",[wCrtDt] ";
                sSQLInsertTestDtl += ",[wCrtBy] ";
                sSQLInsertTestDtl += ",[wUpdDt] ";
                sSQLInsertTestDtl += ",[wUpdBy]) ";
                sSQLInsertTestDtl += " VALUES(";
                sSQLInsertTestDtl += "'" + listTestResult[i].wTestBatchID + "',";
                sSQLInsertTestDtl += "'" + listTestResult[i].wClassName + "' , ";
                sSQLInsertTestDtl += "'" + listTestResult[i].wFunctionName + "' , ";
                sSQLInsertTestDtl += "'" + listTestResult[i].wTestCaseSeqNo.ToString() + "' , ";
                sSQLInsertTestDtl += (listTestResult[i].wTestRID == null) ? "null," : "'" + listTestResult[i].wTestRID.ToString() + "',";
                sSQLInsertTestDtl += "'" + listTestResult[i].wTestStartTime.ToString("yyyy-MM-dd HH:mm:ss") + "',";
                sSQLInsertTestDtl += "'" + listTestResult[i].wTestEndTime.ToString("yyyy-MM-dd HH:mm:ss") + "',";
                sSQLInsertTestDtl += "'" + listTestResult[i].wDuration.ToString() + "',";
                sSQLInsertTestDtl += "N'" + listTestResult[i].wInputJson.Replace("'", "''") + "' , ";
                sSQLInsertTestDtl += "N'" + listTestResult[i].wResultJson.Replace("'", "''") + "' , ";
                sSQLInsertTestDtl += "N'" + listTestResult[i].wTestResult.Replace("'", "''") + "' , ";
                sSQLInsertTestDtl += "N'" + listTestResult[i].wTestResultMessage.Replace("'", "''") + "',";
                sSQLInsertTestDtl += "'" + dtNow + "',";
                sSQLInsertTestDtl += "'" + sUserName + "',";
                sSQLInsertTestDtl += "'" + dtNow + "',";
                sSQLInsertTestDtl += "'" + sUserName + "'";
                sSQLInsertTestDtl += ")";
                sbOutput.AppendLine(sSQLInsertTestDtl);

            }

            // Insert to DB
            using (SqlConnection _sqlConn = new SqlConnection(sConnectionString)) {
                using (SqlCommand _sqlCmd = new SqlCommand()) {
                    _sqlCmd.Connection = _sqlConn;

                    if (_sqlCmd.Connection.State != ConnectionState.Open)
                        _sqlCmd.Connection.Open();

                    _sqlCmd.CommandType = CommandType.Text;
                    _sqlCmd.CommandText = sbOutput.ToString();

                    _sqlCmd.Notification = null;

                    int iResult = _sqlCmd.ExecuteNonQuery();

                }
            }

        }
        [TestFixtureSetUp]
        public static string GetLocalIPAddress() {
            var host = System.Net.Dns.GetHostEntry(System.Net.Dns.GetHostName());
            foreach (var ip in host.AddressList) {
                if (ip.AddressFamily == System.Net.Sockets.AddressFamily.InterNetwork) {
                    return ip.ToString();
                }
            }
            throw new Exception("No network adapters with an IPv4 address in the system!");
        }

        public static TestResultDtlModel AddToTestResult(object pRtnList, string pGUIDForTestBatchNo, Stopwatch pSw, int pTestCaseSeqNo, TestCaseModel pTestCase, string pRtnMsg, bool pIsError,
                                                            Type pResultModel = null, List<TestResultDtlModel> pTestResultList = null) {

            /* Checking 
                => wType = 'UNIT' Or wType = 'UNITCP'  
                    1. Check structure (sp return column < C# result class column eg. sp have 3 column, result class have 5 column)
                       Error show when sp assign result to result class
                        ** 即係用來 check , 當code update 左, 但 sp 未 update, 某D情況 check 不到, 要用 Func.CompareTypeToStoredProcedureResultSet method check
                            _rtnList = __info.GetAgentSummary_Exist(JsonConvert.DeserializeObject<GetAgentSummaryRt>(_t.wInputJson), ref _rtnMsg);
                    2. timeout of sp reponse
                    3. sp result compare with util.mUnitTest Table's wResultJson base on Test Case   (when wType = 'UNITCP')                      
                    4. Keyfield have value
                           if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0) ....
                    
                => wType = 'STRUCTURE'
                    1. Compare sp return column with C# result class (sp return column > C# result class column eg. sp have 5 column, result class have 2 column)
                       point 1 can't this (Func.CompareTypeToStoredProcedureResultSet)
                       ** 以下情況唔 work 
                          - 當 c# result class have extend column (so the result class must more column than sp return)
                          - 當 sp can't get the return column (eg. sys.dm_exec_describe_first_result_set_for_object(OBJECT_ID('spq.GetAgentSummary'), NULL)), 即平時需要係 sp 開頭 臨時寫一個 empty result temp table for dbml 果D)                            
            */

            string _testResult = "";
            string _returnData = "";
            string _sMessage = "";
            string _inputJson = "";
            long? _testRID = null;
            long _elapsedMilliseconds = (pSw != null) ? pSw.ElapsedMilliseconds : 0;
            TestResultDtlModel _testResultDtlModel;
            TestStoreProcInfo _testSPInfo = new TestStoreProcInfo();

            _inputJson = (pTestCase == null) ? "No test data" : pTestCase.wInputJson;  // 有Test case record, 但 input json 可能係 empty
            _testRID = (pTestCase == null) ? null : (long?)pTestCase.RowID;
            DateTime dtStart = DateTime.Now;

            try {
                if (pIsError) {
                    // 如果已經知係 error, 就直接加入 Test Result
                    _sMessage = pRtnMsg;
                    _testResult = "Fail";

                } else {
                    if (IsStructureTestCase(pTestCase.wType)) {
                        // check result set match with current db structure (Compare sp return column with C# result class)
                        // eg. sp have 5 column and result class have 3 column or sp have 3 column and result class have 5 column
                        if (pTestCase.wInputJson == "") {
                            _testResult = "Skip";
                            _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "Skip Structure Checking";
                        } else {
                            _testSPInfo = JsonConvert.DeserializeObject<TestStoreProcInfo>(pTestCase.wInputJson);

                            if (_testSPInfo.wIsSkipCheck == "Y") {
                                _testResult = "Skip";
                                _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "Skip Structure Checking";
                            } else {
                                List<string> _misMatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(pResultModel),
                                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure(_testSPInfo.wSchema, _testSPInfo.wStoredProceName, _testSPInfo.wProjectName), new List<string>());

                                if (_misMatchColList.Count() > 0) {
                                    _testResult = "Fail";
                                    _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "Stored procedure missing: " + String.Join(", ", _misMatchColList.ToArray());
                                }
                            }
                        }
                        // test case success
                        if (_testResult != "Fail") {
                            _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "Structure Test case is passed";
                            _testResult = "Pass";
                        }

                    } else if (IsUnitTestCase(pTestCase.wType) || IsUnitCompareTestCase(pTestCase.wType)) {
                        // Check Unit Test Case
                        if (pRtnMsg.ToUpper() == "OK" || pRtnList != null) {
                            _returnData = JsonConvert.SerializeObject(pRtnList);

                            // method return OK or return list 有 record    
                            if ((pTestCase.wMaxSec > 0 && (pSw.ElapsedMilliseconds / 1000) > pTestCase.wMaxSec)) {
                                // check time limit exceed (timeout)
                                _testResult = "Fail";
                                _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + ((pTestCase.wMaxSec > 0 && (pSw.ElapsedMilliseconds * 1000) > pTestCase.wMaxSec) ? (" Time is longer than expected: " + (pSw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                            } else if (pRtnList == null) {
                                // method return ok but return list 無 record
                                _testResult = "Fail";
                                _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "There is no result output from Stored Procedure";
                            }

                            // Compare Result
                            if (IsUnitCompareTestCase(pTestCase.wType) && pTestCase.wResultJson != "") {
                                if (pTestCase.wResultJson != _returnData) {
                                    _testResult = "Fail";
                                    _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "Result Compare Not Match";
                                }
                            }

                            // test case success
                            if (_testResult != "Fail") {
                                _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "Test case is passed";
                                _testResult = "Pass";
                            }
                        } else {
                            _testResult = "Fail";
                            _sMessage = pRtnMsg;
                        }
                    } else {
                        _testResult = "Fail";
                        _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "Invalid wType :" + pTestCase.wType;

                    }
                }
            } catch (Exception _ex) {
                _testResult = "Fail";
                _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + _ex.Message;
            }

            _testResultDtlModel = Func.GetTestResultObject(pGUIDForTestBatchNo, dtStart, DateTime.Now, _elapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                                    TestContext.CurrentContext.Test.MethodName, pTestCaseSeqNo, _inputJson, _returnData, _testResult, _sMessage, _testRID);
            if (pTestResultList != null)
                pTestResultList.Add(_testResultDtlModel);

            return _testResultDtlModel;
        }

        public static bool IsUnitTestCase(string pType) {
            bool _rtn = false;
            if (pType == "UNIT") {
                _rtn = true;
            }
            return _rtn;
        }
        public static bool IsStructureTestCase(string pType) {
            bool _rtn = false;
            if (pType == "STRUCTURE") {
                _rtn = true;
            }
            return _rtn;
        }

        public static bool IsUnitCompareTestCase(string pType) {
            bool _rtn = false;
            if (pType == "UNITCP") {
                _rtn = true;
            }
            return _rtn;
        }
    }
}
