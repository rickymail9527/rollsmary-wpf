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
            List<string> _resultSetColList = resultSetDataTable.Select(s => s.wColumnName).ToList();
            List<string> _mismatchColList = typeDict.Keys.Select(s => s).Where(w => !_resultSetColList.Contains(w) && !ignoredColumnName.Contains(w)).ToList();

            return _mismatchColList;
        }

        public static TestResultDtlModel GetTestResultObject(string sTestBatchID, DateTime dtStart, DateTime dtEnd, long iDuration, string sClassName, string sFunctionName, int iTestCaseSeqNo, string sInputJson, string sOutputJson, string sTestResult, string sTestResultMessage) {
            TestResultDtlModel testresult = new TestResultDtlModel() {
                wDuration = iDuration,
                wTestBatchID = sTestBatchID,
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

            string sSQLInsertTest = " INSERT INTO [UnitTest].[dbo].[UnitTestResult] ([wTestProcessID],[wTestBatchID] ";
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
                string sSQLInsertTestDtl = "INSERT INTO [UnitTest].[dbo].[UnitTestResultDtl]";

                sSQLInsertTestDtl += "([wTestBatchID] ";
                sSQLInsertTestDtl += ",[wClassName] ";
                sSQLInsertTestDtl += ",[wFunctionName] ";
                sSQLInsertTestDtl += ",[wTestSeqNo] ";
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
        public static TestResultDtlModel AddToTestResult(object _rtnList, string sGUIDForTestBatchNo, Stopwatch _sw, int iTestCaseSeqNo, TestCaseModel _t, string rtnMsg, bool isError) {

            string testResult = "";
            string returnData = "";
            string sMessage = "";
            string inputJson = "";
            if (_t == null) {
                inputJson = "No test data.";
            } else {
                inputJson = _t.wInputJson;
            }
            DateTime dtStart = DateTime.Now;
            if (isError) {
                sMessage = rtnMsg;
                testResult = "Fail";

            } else {

                if (rtnMsg.ToUpper() == "OK" || _rtnList != null) {
                    if ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                        testResult = "Fail";
                        sMessage = rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    } else if (_rtnList == null) {
                        testResult = "Fail";
                        sMessage = "There is no result output from Stored Procedure.";
                    } else {
                        sMessage = "Test case is passed";
                        testResult = "Pass";
                        returnData = JsonConvert.SerializeObject(_rtnList);
                    }
                } else {
                    testResult = "Fail";
                    sMessage = rtnMsg;
                }
                //if (rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                //    sMessage = rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                //} else if (_rtnList == null) {
                //    testResult = "Fail";
                //    sMessage = rtnMsg;

                //} else {
                //    sMessage = "Test case is passed";
                //    testResult = "Pass";
                //    returnData = JsonConvert.SerializeObject(_rtnList);
                //}
            }
            return Func.GetTestResultObject(sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, inputJson, returnData, testResult, sMessage);

        }
    }
}
