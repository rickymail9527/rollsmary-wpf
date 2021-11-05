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
using System.Globalization;
using System.Collections;
using System.Configuration;
using System.Xml.Linq;
using AcsFabric.Data.Helper;
using System.Runtime.Serialization.Formatters.Binary;
using RollsMary.Share.Global.Constants;

//test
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
            List<string> _resultSetColList = resultSetDataTable.Select(s => s.wColumnName != null ? s.wColumnName.ToLower() : s.wColumnName).ToList();
            List<string> _mismatchColList = typeDict.Keys.Select(s => s).Where(w => !_resultSetColList.Contains(w.ToLower()) && !ignoredColumnName.Contains(w.ToLower())).ToList();

            return _mismatchColList;
        }

        public static TestResultDtlModel GetTestResultObject(string sTestBatchID, DateTime dtStart, DateTime dtEnd, long iDuration, string sClassName, string sFunctionName,
                                                                int iTestCaseSeqNo, string sInputJson, string sOutputJson, string sTestResult, string sTestResultMessage,
                                                                int sRtnCode = 0, long? sTestRID = null, int sResultLen = 0) {
            TestResultDtlModel testresult = new TestResultDtlModel() {
                wDuration = iDuration,
                wProjectName = RollsMary.UnitTest.Global.TestInfo.Info().TestInfoDtl.Where(q => q.ClassName == TestContext.CurrentContext.Test.ClassName).Select(q => q.ProjectName).FirstOrDefault(),
                wTestBatchID = sTestBatchID,
                wTestRID = sTestRID,
                wTestStartTime = dtStart,
                wTestEndTime = dtEnd,
                wClassName = sClassName,
                wFunctionName = sFunctionName,
                wTestCaseSeqNo = iTestCaseSeqNo,
                wInputJson = sInputJson,
                wUrlPath = "",
                wResultJson = sOutputJson,
                wTestResult = sTestResult,
                wResultLen = sResultLen,
                wTestResultMessage = sTestResultMessage,
                wRtnCode = sRtnCode
            };

            return testresult;

        }

        public static bool SaveTestResult(DateTime? dtTestStartTime, List<TestResultDtlModel> listTestResult, int iPassCount, int iFailCount, string sConnectionString, string testProcessID = "") {
            /* no need to skip when count is zero, need to update PassCount at AfterAllTest
            if (listTestResult.Count == 0) {
                return;
            }
            */
            bool _rtn = false;

            try {
                sConnectionString = System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString; // config from xxx.Data.Tests

                StringBuilder _sbOutput = new StringBuilder();
                string _sUserName = Environment.UserName;
                string _sMachineName = Environment.MachineName;
                string _sIPAddress = GetLocalIPAddress();
                string _dtNow = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");

                // Insert to DB
                int _sErrCode;
                string _sErrMsg;
                // XElement pXML = null;
                //string _pXMLStr = Transform.ToXML<TestResultDtlModel>(listTestResult).InnerXml;
                string _pXMLStr = Newtonsoft.Json.JsonConvert.SerializeObject(listTestResult);
                //pXML = _pXMLStr;
                //pXML = XElement.Parse(_pXMLStr);

                TestInfoDtlModel _testInfoDtlRec;
                _testInfoDtlRec = RollsMary.UnitTest.Global.TestInfo.Info().TestInfoDtl.Where(q => q.ClassName == TestContext.CurrentContext.Test.ClassName).FirstOrDefault();


                SqlConnection _sqlConn = new SqlConnection(sConnectionString);
                SqlCommand _sqlCmd = new SqlCommand("qaSpa.IntegrationTest_AddTestResult", _sqlConn);
                _sqlCmd.CommandType = CommandType.StoredProcedure;
                _sqlCmd.Parameters.Clear();
                _sqlCmd.Parameters.Add("@pJson", SqlDbType.NVarChar, -1).Value = _pXMLStr;
                _sqlCmd.Parameters.Add("@pTestProcessID", SqlDbType.VarChar).Value = RollsMary.UnitTest.Global.TestInfo.Info().TestProcessID;
                _sqlCmd.Parameters.Add("@pTestBatchID", SqlDbType.VarChar).Value = _testInfoDtlRec.TestBatchID;
                _sqlCmd.Parameters.Add("@pTestEnvironment", SqlDbType.VarChar).Value = UnitTest.Data.Repository.GetTestEnvironment;
                _sqlCmd.Parameters.Add("@pTestStartTime", SqlDbType.DateTime2).Value = _testInfoDtlRec.TestStartTime;
                _sqlCmd.Parameters.Add("@pPassCount", SqlDbType.Int).Value = iPassCount;
                _sqlCmd.Parameters.Add("@pFailcount", SqlDbType.Int).Value = iFailCount;
                _sqlCmd.Parameters.Add("@pUpdDt", SqlDbType.DateTime).Value = _dtNow;
                _sqlCmd.Parameters.Add("@pUpdBy", SqlDbType.VarChar).Value = _sUserName;
                _sqlCmd.Parameters.Add("@pMachineName", SqlDbType.VarChar).Value = _sMachineName;
                _sqlCmd.Parameters.Add("@pIPAddress", SqlDbType.VarChar).Value = _sIPAddress;
                _sqlCmd.Parameters.Add("@pErrCode", SqlDbType.Int);
                _sqlCmd.Parameters.Add("@pErrMsg", SqlDbType.NVarChar, 200);
                _sqlCmd.Parameters["@pErrCode"].Direction = ParameterDirection.Output;
                _sqlCmd.Parameters["@pErrMsg"].Direction = ParameterDirection.Output;

                _sqlConn.Open();
                _sqlCmd.ExecuteNonQuery();
                _sqlConn.Close();

                _sErrCode = (int)_sqlCmd.Parameters["@pErrCode"].Value;
                _sErrMsg = _sqlCmd.Parameters["@pErrMsg"].Value.ToString();

                _rtn = true;

            } catch (Exception _ex) {
                _rtn = false;
                throw;
            }
            return _rtn;
        }


        public static bool SaveTestFlowResult(DateTime? dtTestStartTime, List<TestFlowResultDtlModel> listTestResult, int iPassCount, int iFailCount, string sConnectionString, string testProcessID = "") {
            /* no need to skip when count is zero, need to update PassCount at AfterAllTest
            if (listTestResult.Count == 0) {
                return;
            }
            */
            bool _rtn = false;

            try {
                sConnectionString = System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString; // config from xxx.Data.Tests

                StringBuilder _sbOutput = new StringBuilder();
                string _sUserName = Environment.UserName;
                string _sMachineName = Environment.MachineName;
                string _sIPAddress = GetLocalIPAddress();
                string _dtNow = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");

                // Insert to DB
                int _sErrCode;
                string _sErrMsg;
                XElement pXML = null;
                string _pXMLStr = Transform.ToXML<TestFlowResultDtlModel>(listTestResult).InnerXml;
                _pXMLStr = _pXMLStr.Replace("&#xB;", "");   // \v
                pXML = XElement.Parse(_pXMLStr);

                TestInfoDtlModel _testInfoDtlRec;
                _testInfoDtlRec = RollsMary.UnitTest.Global.TestInfo.Info().TestInfoDtl.Where(q => q.ClassName == TestContext.CurrentContext.Test.ClassName).FirstOrDefault();


                SqlConnection _sqlConn = new SqlConnection(sConnectionString);
                SqlCommand _sqlCmd = new SqlCommand("qaSpa.ScenarioTest_AddTestResult", _sqlConn);
                _sqlCmd.CommandType = CommandType.StoredProcedure;
                _sqlCmd.Parameters.Clear();
                _sqlCmd.Parameters.Add("@pXML", SqlDbType.Xml).Value = pXML.ToString();
                _sqlCmd.Parameters.Add("@pTestProcessID", SqlDbType.VarChar).Value = RollsMary.UnitTest.Global.TestInfo.Info().TestProcessID;
                _sqlCmd.Parameters.Add("@pTestBatchID", SqlDbType.VarChar).Value = _testInfoDtlRec.TestBatchID;
                _sqlCmd.Parameters.Add("@pTestEnvironment", SqlDbType.VarChar).Value = UnitTest.Data.Repository.GetTestEnvironment;
                _sqlCmd.Parameters.Add("@pTestStartTime", SqlDbType.DateTime2).Value = _testInfoDtlRec.TestStartTime;
                _sqlCmd.Parameters.Add("@pUpdDt", SqlDbType.DateTime).Value = _dtNow;
                _sqlCmd.Parameters.Add("@pUpdBy", SqlDbType.VarChar).Value = _sUserName;
                _sqlCmd.Parameters.Add("@pMachineName", SqlDbType.VarChar).Value = _sMachineName;
                _sqlCmd.Parameters.Add("@pIPAddress", SqlDbType.VarChar).Value = _sIPAddress;
                _sqlCmd.Parameters.Add("@pErrCode", SqlDbType.Int);
                _sqlCmd.Parameters.Add("@pErrMsg", SqlDbType.NVarChar, 200);
                _sqlCmd.Parameters["@pErrCode"].Direction = ParameterDirection.Output;
                _sqlCmd.Parameters["@pErrMsg"].Direction = ParameterDirection.Output;

                _sqlConn.Open();
                _sqlCmd.ExecuteNonQuery();
                _sqlConn.Close();

                _sErrCode = (int)_sqlCmd.Parameters["@pErrCode"].Value;
                _sErrMsg = _sqlCmd.Parameters["@pErrMsg"].Value.ToString();

                _rtn = true;

            } catch (Exception) {
                _rtn = false;
                throw;
            }
            return _rtn;
        }

        public static bool SaveTestFlowResultDtlCall(List<TestFlowResultDtlModel> listTestResult) {
            bool _rtn = false;

            try {
                string _sConnectionString = System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString; // config from xxx.Data.Tests

                // Insert to DB
                TestInfoDtlModel _testInfoDtlRec;
                _testInfoDtlRec = RollsMary.UnitTest.Global.TestInfo.Info().TestInfoDtl.Where(q => q.ClassName == TestContext.CurrentContext.Test.ClassName).FirstOrDefault();
                //
                TestFlowResultDtlModel _rec = listTestResult.FirstOrDefault();
                //
                SqlConnection _sqlConn = new SqlConnection(_sConnectionString);
                SqlCommand _sqlCmd = new SqlCommand("qaSpa.ScenarioTest_AddTestResultDtlCall", _sqlConn);
                _sqlCmd.CommandType = CommandType.StoredProcedure;
                _sqlCmd.Parameters.Clear();

                _sqlCmd.Parameters.Add("@pBatchID", SqlDbType.VarChar).Value = _testInfoDtlRec.TestBatchID;
                _sqlCmd.Parameters.Add("@pTestFlowRID", SqlDbType.Int).Value = _rec.wTestFlowRID;
                _sqlCmd.Parameters.Add("@pError", SqlDbType.VarChar).Value = _rec.wError;
                _sqlCmd.Parameters.Add("@pMsg", SqlDbType.VarChar).Value = _rec.wMsg;
                _sqlCmd.Parameters.Add("@pCode", SqlDbType.Int).Value = _rec.wCode;
                _sqlCmd.Parameters.Add("@pInputJson", SqlDbType.VarChar).Value = _rec.wInputJson;
                _sqlCmd.Parameters.Add("@pResultJson", SqlDbType.VarChar).Value = _rec.wResultJson;
                _sqlCmd.Parameters.Add("@pResultLen", SqlDbType.Int).Value = _rec.wCode;
                _sqlCmd.Parameters.Add("@pUrlPath", SqlDbType.VarChar).Value = _rec.wResultJson;
                _sqlCmd.Parameters.Add("@pTimestamp", SqlDbType.DateTime).Value = _rec.wTimestamp;
                _sqlCmd.Parameters.Add("@pLatency", SqlDbType.VarChar).Value = _rec.wLatency;
                _sqlCmd.Parameters.Add("@pGUID", SqlDbType.VarChar).Value = _rec.wGUID;

                _sqlConn.Open();
                _sqlCmd.ExecuteNonQuery();
                _sqlConn.Close();

                _rtn = true;

            } catch (Exception) {
                _rtn = false;
                throw;
            }
            return _rtn;
        }

        //public static bool GetPokerTranInfo(TestPokerAgentInfoRt pRt,  string sConnectionString, ref TestPokerAgentInfoRp pRtnJson, ref string pErrMsg) {           
        //    bool _rtn = false;
        //    string _rtnJson = "";
        //    int _errCode = 0;
        //    try {
        //        sConnectionString = ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString; // config from xxx.Data.Tests

        //        string _pStr = JsonConvert.SerializeObject(pRt);
        //        SqlConnection _sqlConn = new SqlConnection(sConnectionString);
        //        SqlCommand _sqlCmd = new SqlCommand("RollsmarySpq.Poker_GetAgentInfo", _sqlConn);
        //        _sqlCmd.CommandType = CommandType.StoredProcedure;
        //        _sqlCmd.Parameters.Clear();
        //        _sqlCmd.Parameters.Add("@pJson", SqlDbType.NVarChar, -1).Value = _pStr;
        //        _sqlCmd.Parameters.Add("@pRtnJson", SqlDbType.NVarChar, -1);
        //        _sqlCmd.Parameters.Add("@pErrCode", SqlDbType.Int);
        //        _sqlCmd.Parameters.Add("@pErrMsg", SqlDbType.NVarChar, 200);
        //        _sqlCmd.Parameters["@pRtnJson"].Direction = ParameterDirection.Output;
        //        _sqlCmd.Parameters["@pErrCode"].Direction = ParameterDirection.Output;
        //        _sqlCmd.Parameters["@pErrMsg"].Direction = ParameterDirection.Output;

        //        _sqlConn.Open();
        //        _sqlCmd.ExecuteNonQuery();
        //        _sqlConn.Close();

        //        _rtnJson = _sqlCmd.Parameters["@pRtnJson"].Value.ToString();
        //        _errCode = (int)_sqlCmd.Parameters["@pErrCode"].Value;
        //        pErrMsg = _sqlCmd.Parameters["@pErrMsg"].Value.ToString();

        //        if (_errCode == 0) { 
        //            _rtn = true;
        //            pErrMsg = "OK";
        //            pRtnJson = JsonConvert.DeserializeObject<TestPokerAgentInfoRp>(_rtnJson);                  
        //        } else {
        //            pErrMsg = _errCode.ToString() + ":"  + pErrMsg ;
        //        }

        //    } catch (Exception) {
        //        _rtn = false;
        //        throw;
        //    }
        //    return _rtn;
        //}

        /*
        public static bool SaveTestFlowTran(string pBatchID, long pFlowRID, TestFlowTranModel pTestFlowTran, string sConnectionString, ref int pErrCode, ref string pErrMsg) {
            bool _rtn = false;
            try {
                sConnectionString = System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString; // config from xxx.Data.Tests
                StringBuilder _sbOutput = new StringBuilder();

                // Insert to DB
                int _sErrCode;
                string _sErrMsg;
                XElement pXML = null;

                List<TestFlowTranModel> _tr = new List<TestFlowTranModel>();
                _tr.Add(pTestFlowTran);

                string _pXMLStr = Transform.ToXML(_tr).InnerXml;
                pXML = XElement.Parse(_pXMLStr);


                SqlConnection _sqlConn = new SqlConnection(sConnectionString);
                SqlCommand _sqlCmd = new SqlCommand("qaSpa.ScenarioTest_SetTestFlowTran", _sqlConn);
                _sqlCmd.CommandType = CommandType.StoredProcedure;
                _sqlCmd.Parameters.Clear();
                _sqlCmd.Parameters.Add("@pXML", SqlDbType.Xml).Value = pXML.ToString();
                _sqlCmd.Parameters.Add("@pBatchID", SqlDbType.VarChar).Value = pBatchID;
                _sqlCmd.Parameters.Add("@pFlowRID", SqlDbType.BigInt).Value = pFlowRID;
                _sqlCmd.Parameters.Add("@pErrCode", SqlDbType.Int);
                _sqlCmd.Parameters.Add("@pErrMsg", SqlDbType.NVarChar, 200);
                _sqlCmd.Parameters["@pErrCode"].Direction = ParameterDirection.Output;
                _sqlCmd.Parameters["@pErrMsg"].Direction = ParameterDirection.Output;

                _sqlConn.Open();
                _sqlCmd.ExecuteNonQuery();
                _sqlConn.Close();

                _sErrCode = (int)_sqlCmd.Parameters["@pErrCode"].Value;
                _sErrMsg = _sqlCmd.Parameters["@pErrMsg"].Value.ToString();

                pErrCode = _sErrCode;
                pErrMsg = _sErrMsg;

                _rtn = true;

            } catch (Exception) {
                _rtn = false;
                throw;
            }
            return _rtn;
        }
        */

        /*
        public static bool CompareTestTran(string pBatchID, long pFlowRID, string pFieldLst, string pSourceLst, string sConnectionString, ref int pErrCode, ref string pErrMsg) {
            bool _rtn = false;
            try {
                sConnectionString = System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString; // config from xxx.Data.Tests
                StringBuilder _sbOutput = new StringBuilder();

                // Insert to DB
                int _sErrCode;
                string _sErrMsg;
                XElement pXML = null;
                List<TestFlowTranModel> _tr = new List<TestFlowTranModel>();
                _tr.Add(new TestFlowTranModel() { wFieldLst = pFieldLst, wSourceLst = pSourceLst });


                string _pXMLStr = Transform.ToXML(_tr).InnerXml;
                pXML = XElement.Parse(_pXMLStr);


                SqlConnection _sqlConn = new SqlConnection(sConnectionString);
                SqlCommand _sqlCmd = new SqlCommand("qaSpa.ScenarioTest_SetKeyCompare", _sqlConn);
                _sqlCmd.CommandType = CommandType.StoredProcedure;
                _sqlCmd.Parameters.Clear();
                _sqlCmd.Parameters.Add("@pXML", SqlDbType.Xml).Value = pXML.ToString();
                _sqlCmd.Parameters.Add("@pBatchID", SqlDbType.VarChar).Value = pBatchID;
                _sqlCmd.Parameters.Add("@pFlowRID", SqlDbType.BigInt).Value = pFlowRID;
                _sqlCmd.Parameters.Add("@pErrCode", SqlDbType.Int);
                _sqlCmd.Parameters.Add("@pErrMsg", SqlDbType.NVarChar, 200);
                _sqlCmd.Parameters["@pErrCode"].Direction = ParameterDirection.Output;
                _sqlCmd.Parameters["@pErrMsg"].Direction = ParameterDirection.Output;

                _sqlConn.Open();
                _sqlCmd.ExecuteNonQuery();
                _sqlConn.Close();

                _sErrCode = (int)_sqlCmd.Parameters["@pErrCode"].Value;
                _sErrMsg = _sqlCmd.Parameters["@pErrMsg"].Value.ToString();

                pErrCode = _sErrCode;
                pErrMsg = _sErrMsg;
                if (pErrCode == 0)
                    _rtn = true;
                else
                    _rtn = false;

            } catch (Exception) {
                _rtn = false;
                throw;
            }
            return _rtn;
        }
        */
        public static bool SetKeyAndCompareTran(string pBatchID, TestFlowCaseModel pTestFlowCase, string pRefKey, int pDelayTime, string sConnectionString, ref string pRtn, ref int pErrCode, ref string pErrMsg) {
            bool _rtn = false;
            try {
                sConnectionString = System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString; // config from xxx.Data.Tests
                StringBuilder _sbOutput = new StringBuilder();

                // Insert to DB
                string _sRtn;
                int _sErrCode;
                string _sErrMsg;

                SqlConnection _sqlConn = new SqlConnection(sConnectionString);
                SqlCommand _sqlCmd = new SqlCommand("qaSpa.ScenarioTest_SetKeyCompare", _sqlConn);
                _sqlCmd.CommandTimeout = _sqlCmd.CommandTimeout + pDelayTime;
                _sqlCmd.CommandType = CommandType.StoredProcedure;
                _sqlCmd.Parameters.Clear();
                _sqlCmd.Parameters.Add("@pBatchID", SqlDbType.VarChar).Value = pBatchID;
                _sqlCmd.Parameters.Add("@pFlowRID", SqlDbType.BigInt).Value = pTestFlowCase.RowID;
                _sqlCmd.Parameters.Add("@pFeature", SqlDbType.VarChar).Value = pTestFlowCase.wFeature;
                _sqlCmd.Parameters.Add("@pProcessGrp", SqlDbType.VarChar).Value = pTestFlowCase.wProcessGrp;
                _sqlCmd.Parameters.Add("@pMethod", SqlDbType.VarChar).Value = pTestFlowCase.wMethod;
                _sqlCmd.Parameters.Add("@pIsReplaceOldData", SqlDbType.VarChar).Value = "N";
                _sqlCmd.Parameters.Add("@pPartialResultName", SqlDbType.NVarChar).Value = pTestFlowCase.wParamExt;
                _sqlCmd.Parameters.Add("@pRefKey", SqlDbType.VarChar).Value = pRefKey;
                _sqlCmd.Parameters.Add("@pDelayTime", SqlDbType.Int).Value = pDelayTime;
                _sqlCmd.Parameters.Add("@pRtn", SqlDbType.NVarChar, 3000);
                _sqlCmd.Parameters.Add("@pErrCode", SqlDbType.Int);
                _sqlCmd.Parameters.Add("@pErrMsg", SqlDbType.NVarChar, int.MaxValue);
                _sqlCmd.Parameters["@pRtn"].Direction = ParameterDirection.Output;
                _sqlCmd.Parameters["@pErrCode"].Direction = ParameterDirection.Output;
                _sqlCmd.Parameters["@pErrMsg"].Direction = ParameterDirection.Output;

                _sqlConn.Open();
                _sqlCmd.ExecuteNonQuery();
                _sqlConn.Close();

                _sRtn = _sqlCmd.Parameters["@pRtn"].Value.ToString();
                _sErrCode = (int)_sqlCmd.Parameters["@pErrCode"].Value;
                _sErrMsg = _sqlCmd.Parameters["@pErrMsg"].Value.ToString();

                pRtn = _sRtn;
                pErrCode = _sErrCode;
                pErrMsg = _sErrMsg;
                if (pErrCode == 0)
                    _rtn = true;
                else
                    _rtn = false;

            } catch (Exception ex) {
                _rtn = false;
                throw;
            }
            return _rtn;
        }

        public static bool SetKeyFlowTran(string pBatchID, long pFlowRID, TestFlowCaseModel pTestFlowCase, string pRefKey, string pProjectName, string sConnectionString, ref int pErrCode, ref string pErrMsg) {
            bool _rtn = false;
            try {
                sConnectionString = System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString; // config from xxx.Data.Tests
                StringBuilder _sbOutput = new StringBuilder();

                int _sErrCode;
                string _sErrMsg;
                //XElement pXML = null;
                //List<TestCaseModel> _lst = new List<TestCaseModel>();

                //if (pIsSkipConvert == "N") {                  
                //    TestCaseModel _rt = JsonConvert.DeserializeObject<TestCaseModel>(pTestFlowCase.wParamExt);                   
                //    _lst.Add(_rt);                   
                //}
                //string _pXMLStr = Transform.ToXML<TestCaseModel>(_lst).InnerXml;
                //pXML = XElement.Parse(_pXMLStr);

                SqlConnection _sqlConn = new SqlConnection(sConnectionString);
                SqlCommand _sqlCmd = new SqlCommand("qaSpa.ScenarioTest_SetKeyFlowTran", _sqlConn);
                _sqlCmd.CommandType = CommandType.StoredProcedure;
                _sqlCmd.Parameters.Clear();
                //_sqlCmd.Parameters.Add("@pXML", SqlDbType.Xml).Value = pXML.ToString();
                _sqlCmd.Parameters.Add("@pBatchID", SqlDbType.VarChar).Value = pBatchID;
                _sqlCmd.Parameters.Add("@pFlowRID", SqlDbType.BigInt).Value = pFlowRID;
                _sqlCmd.Parameters.Add("@pRefKeyJson", SqlDbType.NVarChar).Value = pRefKey;
                _sqlCmd.Parameters.Add("@pProjectName", SqlDbType.VarChar).Value = pProjectName;
                _sqlCmd.Parameters.Add("@pErrCode", SqlDbType.Int);
                _sqlCmd.Parameters.Add("@pErrMsg", SqlDbType.NVarChar, 3000);
                _sqlCmd.Parameters["@pErrCode"].Direction = ParameterDirection.Output;
                _sqlCmd.Parameters["@pErrMsg"].Direction = ParameterDirection.Output;

                _sqlConn.Open();
                _sqlCmd.ExecuteNonQuery();
                _sqlConn.Close();

                _sErrCode = (int)_sqlCmd.Parameters["@pErrCode"].Value;
                _sErrMsg = _sqlCmd.Parameters["@pErrMsg"].Value.ToString();


                pErrCode = _sErrCode;
                pErrMsg = _sErrMsg;
                if (pErrCode == 0)
                    _rtn = true;
                else
                    _rtn = false;

            } catch (Exception ex) {
                _rtn = false;
                throw;
            }
            return _rtn;
        }
        public static void SetFlowTestTranDel(string pBatchID, long pFlowRID, TestFlowCaseModel pTestFlowCase, string sConnectionString, ref string pRtnMsg) {
            //bool _rtn = false;
            try {
                sConnectionString = System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString; // config from xxx.Data.Tests
                StringBuilder _sbOutput = new StringBuilder();

                int _sErrCode;
                string _sErrMsg;

                SqlConnection _sqlConn = new SqlConnection(sConnectionString);
                SqlCommand _sqlCmd = new SqlCommand("qaSpa.ScenarioTest_SetTestTranDel", _sqlConn);
                _sqlCmd.CommandType = CommandType.StoredProcedure;
                _sqlCmd.Parameters.Clear();
                _sqlCmd.Parameters.Add("@pBatchID", SqlDbType.VarChar).Value = pBatchID;
                _sqlCmd.Parameters.Add("@pFlowRID", SqlDbType.BigInt).Value = pFlowRID;
                _sqlCmd.Parameters.Add("@pFeature", SqlDbType.VarChar).Value = pTestFlowCase.wFeature;
                _sqlCmd.Parameters.Add("@pProcessGrp", SqlDbType.VarChar).Value = pTestFlowCase.wProcessGrp;
                _sqlCmd.Parameters.Add("@pMethod", SqlDbType.VarChar).Value = pTestFlowCase.wMethod;
                _sqlCmd.Parameters.Add("@pErrCode", SqlDbType.Int);
                _sqlCmd.Parameters.Add("@pErrMsg", SqlDbType.NVarChar, 3000);
                _sqlCmd.Parameters["@pErrCode"].Direction = ParameterDirection.Output;
                _sqlCmd.Parameters["@pErrMsg"].Direction = ParameterDirection.Output;

                _sqlConn.Open();
                _sqlCmd.ExecuteNonQuery();
                _sqlConn.Close();

                _sErrCode = (int)_sqlCmd.Parameters["@pErrCode"].Value;
                _sErrMsg = _sqlCmd.Parameters["@pErrMsg"].Value.ToString();

                if (_sErrCode == 0) {
                    pTestFlowCase.wRtnErrCode = _sErrCode;
                    pTestFlowCase.wRtnMsg = "OK";
                } else {
                    pTestFlowCase.wRtnErrCode = _sErrCode;
                    pTestFlowCase.wRtnMsg = _sErrMsg;
                }
                pRtnMsg = pTestFlowCase.wRtnMsg;

            } catch (Exception ex) {
                // _rtn = false;
                pTestFlowCase.wRtnErrCode = 999;
                pTestFlowCase.wRtnMsg = ex.Message;
                throw;
            }
            //return _rtn;
        }


        public static bool SetProcessTeleBetApprovalFundInComplete_End(string pConnectionString, TestCaseRt pTestCase, ref int pErrCode, ref string pErrMsg) {
            bool _rtn = false;
            try {
                StringBuilder _sbOutput = new StringBuilder();

                // Insert to DB
                string _sRtn;
                int _sErrCode;
                string _sErrMsg;

                SqlConnection _sqlConn = new SqlConnection(pConnectionString);
                SqlCommand _sqlCmd = new SqlCommand("spa.SetProcessTeleBetApprovalFundInComplete_End", _sqlConn);
                _sqlCmd.CommandType = CommandType.StoredProcedure;
                _sqlCmd.Parameters.Clear();
                _sqlCmd.Parameters.Add("@pTelebetTranDtlRID", SqlDbType.BigInt).Value = pTestCase.pRowID;
                _sqlCmd.Parameters.Add("@pResponseStatus", SqlDbType.Char).Value = pTestCase.pStatus;
                _sqlCmd.Parameters.Add("@pUpdBy", SqlDbType.BigInt).Value = pTestCase.pUpdBy;
                _sqlCmd.Parameters.Add("@pMainCompNo", SqlDbType.Int).Value = pTestCase.pCompNo;
                _sqlCmd.Parameters.Add("@pTestMode", SqlDbType.Int).Value = 0;
                _sqlCmd.Parameters.Add("@pNonceToken", SqlDbType.VarChar).Value = "";
                _sqlCmd.Parameters.Add("@pErrCode", SqlDbType.Int);
                _sqlCmd.Parameters.Add("@pErrMsg", SqlDbType.NVarChar, 200);
                _sqlCmd.Parameters["@pErrCode"].Direction = ParameterDirection.Output;
                _sqlCmd.Parameters["@pErrMsg"].Direction = ParameterDirection.Output;

                _sqlConn.Open();
                _sqlCmd.ExecuteNonQuery();
                _sqlConn.Close();

                _sErrCode = (int)_sqlCmd.Parameters["@pErrCode"].Value;
                _sErrMsg = _sqlCmd.Parameters["@pErrMsg"].Value.ToString();

                pErrCode = _sErrCode;
                pErrMsg = _sErrMsg;
                if (pErrCode == 0)
                    _rtn = true;
                else
                    _rtn = false;

            } catch (Exception ex) {
                _rtn = false;
                pErrMsg += " Exception:" + ex.Message;
                throw;
            }
            return _rtn;
        }

        //public static bool RecalTelebetWalletBal_ByAgentCodeIn(string pConnectionString, string pAgentCodeIn, ref object pRtnList, ref string pRtnMsg) {
        //    bool _rtn = false;
        //    try {
        //        StringBuilder _sbOutput = new StringBuilder();

        //        SqlConnection _sqlConn = new SqlConnection(pConnectionString);
        //        SqlCommand _sqlCmd = new SqlCommand("util.RecalTelebetWalletBal_ByAgentCodeIn", _sqlConn);
        //        _sqlCmd.CommandType = CommandType.StoredProcedure;
        //        _sqlCmd.Parameters.Clear();
        //        _sqlCmd.Parameters.Add("@pAgentCodeIn", SqlDbType.VarChar).Value = pAgentCodeIn;
        //        _sqlCmd.Parameters.Add("@pActionType", SqlDbType.VarChar).Value = "";
        //        _sqlCmd.Parameters.Add("@pTestMode", SqlDbType.Int).Value = 0;

        //        _sqlConn.Open();
        //        _sqlCmd.ExecuteNonQuery();
        //        _sqlConn.Close();
        //        _rtn = true;
        //        pRtnList = "Deleted";

        //    } catch (Exception ex) {
        //        _rtn = false;
        //        pRtnMsg += " Exception:" + ex.Message;
        //        throw;
        //    }
        //    return _rtn;
        //}


        //public static bool SetTestFlowTran_Del(string pBatchID, long pFlowRID, string sConnectionString, ref int pErrCode, ref string pErrMsg) {
        //    bool _rtn = false;
        //    try {
        //        sConnectionString = System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString; // config from xxx.Data.Tests
        //        StringBuilder _sbOutput = new StringBuilder();

        //        int _sErrCode;
        //        string _sErrMsg;                
        //        SqlConnection _sqlConn = new SqlConnection(sConnectionString);
        //        SqlCommand _sqlCmd = new SqlCommand("spa.SetTestFlowTran_Del", _sqlConn);
        //        _sqlCmd.CommandType = CommandType.StoredProcedure;
        //        _sqlCmd.Parameters.Clear();
        //        _sqlCmd.Parameters.Add("@pBatchID", SqlDbType.VarChar).Value = pBatchID;
        //        _sqlCmd.Parameters.Add("@pFlowRID", SqlDbType.BigInt).Value = pFlowRID;
        //        _sqlCmd.Parameters.Add("@pErrCode", SqlDbType.Int);
        //        _sqlCmd.Parameters.Add("@pErrMsg", SqlDbType.NVarChar, 200);
        //        _sqlCmd.Parameters["@pErrCode"].Direction = ParameterDirection.Output;
        //        _sqlCmd.Parameters["@pErrMsg"].Direction = ParameterDirection.Output;

        //        _sqlConn.Open();
        //        _sqlCmd.ExecuteNonQuery();
        //        _sqlConn.Close();

        //        _sErrCode = (int)_sqlCmd.Parameters["@pErrCode"].Value;
        //        _sErrMsg = _sqlCmd.Parameters["@pErrMsg"].Value.ToString();

        //        pErrCode = _sErrCode;
        //        pErrMsg = _sErrMsg;
        //        if (pErrCode == 0)
        //            _rtn = true;
        //        else
        //            _rtn = false;

        //    } catch (Exception) {
        //        _rtn = false;
        //        throw;
        //    }
        //    return _rtn;
        //}

        [OneTimeSetUp]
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
                                                            Type pResultModel, List<TestResultDtlModel> pTestResultList) {

            /* Checking 
                => wType = 'UNIT' Or wType = 'UNITCP'  
                    1. Check structure (sp return column < C# result class column eg. sp have 3 column, result class have 5 column)
                       Error show when sp assign result to result class
                        ** 即係用來 check , 當code update 左, 但 sp 未 update, 某D情況 check 不到, 要用 Func.CompareTypeToStoredProcedureResultSet method check
                            _rtnList = __info.GetAgentSummary_Exist(JsonConvert.DeserializeObject<GetAgentSummaryRt>(_t.InputJson), ref _rtnMsg);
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
            int _resultLen = 0;
            int _rtnCode = 0;
            bool _checkDuration = false;
            bool _checkExpect = false;
            //var _datetimeformat = "yyyy-MM-dd HH:mm:ss:fff";
            //var _dtStart = "";
            //var _dtEnd = "";


            TestResultDtlModel _testResultDtlModel;
            TestStoreProcInfo _testSPInfo = new TestStoreProcInfo();

            _inputJson = (pTestCase == null) ? "No test case" : pTestCase.InputJson;  // 有Test case record, 但 input json 可能係 empty
            _testRID = (pTestCase == null) ? 0 : (long?)pTestCase.RowID;
            //_dtStart = DateTime.Now.AddMilliseconds(_elapsedMilliseconds * -1).ToString(_datetimeformat); // include sp get result time
            DateTime dtStart = DateTime.Now.AddMilliseconds(_elapsedMilliseconds * -1); // include sp get result time
            bool _recordCountPass = true;

            if (pTestCase == null) {
                if (isTerminateCase_Existed(TestContext.CurrentContext.Test.ClassName, TestContext.CurrentContext.Test.MethodName) == true) {
                    _testResultDtlModel = null;
                    goto SaveDB;
                }
            }

            try {
                if (pIsError) {
                    if (pTestCase != null && CheckExpectResult(pTestCase.Type, pTestCase.ExpectTestResult, pTestCase.ResultJson, _returnData, pRtnMsg, ref _testResult, ref _sMessage)) {
                        _checkExpect = true;
                    } else {
                        // 如果已經知係 error, 就直接加入 Test Result
                        _sMessage = pRtnMsg;
                        _testResult = "Fail";
                    }

                } else {
                    if (IsStructureTestCase(pTestCase.Type)) {
                        // structure Check Case
                        // check result set match with current db structure (Compare sp return column with C# result class)
                        // eg. sp have 5 column and result class have 3 column or sp have 3 column and result class have 5 column
                        if (pTestCase.InputJson == "") {
                            _testResult = "Fail";
                            _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "Input Json is Missing";
                        } else {
                            _testSPInfo = JsonConvert.DeserializeObject<TestStoreProcInfo>(pTestCase.InputJson);

                            if (_testSPInfo.wIsSkipCheck == "Y") {
                                _testResult = "Skip";
                                _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "Skip Structure Checking";
                            } else {

                                Dictionary<string, Type> typeDict = Func.GetModelTypeStringList(pResultModel);
                                List<TestStoreProcObjectInfo> _spObjectInfo = RollsMary.UnitTest.Data.Repository.GetStoredProcedureObjectInfo(_testSPInfo.wSchema, _testSPInfo.wStoredProceName, _testSPInfo.wProjectName);
                                if (_spObjectInfo[0].wOjectId == null) {
                                    _testResult = "Fail";
                                    _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "Stored procedure not found: " + _testSPInfo.wProjectName + "." + _testSPInfo.wSchema + "." + _testSPInfo.wStoredProceName;
                                } else {
                                    List<ResultSetModel> resultSetDataTable = RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure(_testSPInfo.wSchema, _testSPInfo.wStoredProceName, _testSPInfo.wProjectName);

                                    bool _getColumn = false;
                                    foreach (ResultSetModel resultSet in resultSetDataTable) {
                                        if (resultSet.wColumnName != null && resultSet.wTypeStr != null) {
                                            _getColumn = true;
                                            break;
                                        }
                                    }

                                    //if (resultSetDataTable.Count == 1 && resultSetDataTable[0].wColumnName == null && resultSetDataTable[0].TypeStr == null) {
                                    if (_getColumn == false) {
                                        _testResult = "Fail";
                                        _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "Can't get SP's result column/ SP without result column: " + _testSPInfo.wProjectName + "." + _testSPInfo.wSchema + "." + _testSPInfo.wStoredProceName;
                                    } else {

                                        List<string> _misMatchColList = Func.CompareTypeToStoredProcedureResultSet(typeDict, resultSetDataTable, new List<string>());

                                        if (_misMatchColList.Count() > 0) {
                                            _testResult = "Fail";
                                            _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "Stored procedure missing: " + String.Join(", ", _misMatchColList.ToArray());
                                        }
                                    }
                                }
                            }
                        }
                        // test case success
                        if (_testResult == "" || _testResult == "Skip") {
                            if (_testResult != "Skip") {
                                _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "Structure Test case is passed";
                            }
                            _testResult = "Pass";
                        }

                    } else if (IsBasicUnitTestCase(pTestCase.Type)) {
                        // Basic Get Case
                        // method return OK or return list 有 record
                        if (pRtnMsg.ToUpper() == "OK" || pRtnList != null) {

                            _returnData = ""; // set to empty (no data compare, no need to store return data)

                            // Preset Data
                            // _returnData = JsonConvert.SerializeObject(pRtnList);

                            /* for testing
                            // Check Record Count
                            _recordCountPass = true;
                            if (pRtnList is IList) {
                                IList _objList = (IList)pRtnList;
                                if (_objList.Count > 50) {
                                    _testResult = "Fail";
                                    _sMessage = "Result Record Count > 50 (too large)";
                                    _returnData = "Result Record Count too large (" + _objList.Count.ToString() + ")";
                                    _recordCountPass = false;
                                }
                            }

                            if (_recordCountPass == true) {
                                _testResult = "Pass";
                                _sMessage = "Test case is passed";
                            }
                            */

                            // for testing (capture the result for review the accurate of input)
                            string _captureReturnList = "Y";
                            string _jsonStr = "";
                            if (pRtnList != null && _captureReturnList == "Y") {
                                try {
                                    /*
                                        1. pRtnList is IList and ((IList)pRtnList).Count > 0
                                        2. pRtnList.GetType().FullName.Contains("System.Collections.Generic.Dictionary")
                                        3. pRtnList is not List, it class model eg. RollsMary.WebAPI.BTM.Models.GetAgentInfoByQRRp
                                    */
                                    _returnData = JsonConvert.SerializeObject(pRtnList);
                                    _resultLen = _returnData.Length;

                                    _returnData = _returnData.Substring(0, (_returnData.Length > 50 ? 50 : _returnData.Length));
                                } catch {
                                    _returnData = "None";
                                }
                            }

                            // check Expect case
                            if (_testResult != "Fail") {
                                _checkExpect = CheckExpectResult(pTestCase.Type, pTestCase.ExpectTestResult, pTestCase.ResultJson, _returnData, pRtnMsg, ref _testResult, ref _sMessage);
                            }

                            // test case success
                            _checkDuration = false;
                            if (_testResult != "Fail") {
                                if (_checkExpect == false && pRtnMsg.ToUpper() != "" && !(new[] { "OK", "SUCCESS" }.Contains(pRtnMsg.ToUpper()))) {
                                    _testResult = "Fail";
                                    _sMessage = "Exception Error: ";
                                    _sMessage += (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "");
                                } else if ((pRtnList == null)) {
                                    // some sp return "OK" but result list is null
                                    // record count can allow zero because only check sp runnable, not for result compare
                                    // but not allow null result list (some result list get from method FirstOrDefault())
                                    _testResult = "Fail";
                                    _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "null result output";
                                } else {
                                    _testResult = "Pass";
                                    _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "");
                                    _sMessage += "Basic Test case is passed";

                                    //// 1. check time limit at code if need, 2. expect case can't check the time limit
                                    //if (_checkDuration == true && pTestCase.wMaxSec > 0 && (pSw.ElapsedMilliseconds / 1000) > pTestCase.wMaxSec) {
                                    //    _sMessage += ", but time is longer than expected: " + (pSw.ElapsedMilliseconds / 1000).ToString() + "sec";
                                    //}
                                }
                            }
                        } else {
                            _testResult = "Fail";
                            _sMessage = pRtnMsg;

                            if (CheckExpectResult(pTestCase.Type, pTestCase.ExpectTestResult, pTestCase.ResultJson, _returnData, pRtnMsg, ref _testResult, ref _sMessage)) {
                                _checkExpect = true;
                            }
                        }
                    } else if (IsCompareUnitTestCase(pTestCase.Type)) {
                        // Result Compare Check Case
                        // method return OK or return list 有 record 
                        if (pRtnMsg.ToUpper() == "OK" || pRtnList != null) {

                            // Check Record Count
                            _recordCountPass = true;
                            if (pRtnList is IList) {
                                IList _objList = (IList)pRtnList;
                                if (_objList.Count > 50) {
                                    _testResult = "Fail";
                                    _sMessage = "Result Record Count > 50 (too large)";
                                    _returnData = "Result Record Count too large (" + _objList.Count.ToString() + ")";
                                    _recordCountPass = false;
                                }
                            }

                            if (_recordCountPass == true) {
                                _testResult = "Pass";
                                _sMessage = "Test case is passed";
                                _returnData = JsonConvert.SerializeObject(pRtnList);
                            }

                            // check Expect case
                            if (_testResult != "Fail") {
                                _checkExpect = CheckExpectResult(pTestCase.Type, pTestCase.ExpectTestResult, pTestCase.ResultJson, _returnData, pRtnMsg, ref _testResult, ref _sMessage);
                            }

                            // test case success
                            _checkDuration = false;
                            if (_testResult != "Fail") {
                                if (_checkExpect == false && pRtnMsg.ToUpper() != "" && !(new[] { "OK", "SUCCESS" }.Contains(pRtnMsg.ToUpper()))) {
                                    _testResult = "Fail";
                                    _sMessage = "Exception Error: ";
                                    _sMessage += (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "");
                                } else if ((pRtnList == null) || ((pRtnList is IList) && ((IList)pRtnList).Count == 0)) {
                                    // recordcount must greater than zero and not allow null result list
                                    _testResult = "Fail";
                                    _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "result count is zero or null result output";
                                } else {
                                    _testResult = "Pass";
                                    _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "Compare Test case is passed";

                                    //// 1. check time limit at code if need, 2. expect case can't check the time limit
                                    //if (_checkDuration == true && pTestCase.wMaxSec > 0 && (pSw.ElapsedMilliseconds / 1000) > pTestCase.wMaxSec) {
                                    //    _sMessage += ", but time is longer than expected: " + (pSw.ElapsedMilliseconds / 1000).ToString() + "sec";
                                    //}
                                }
                            }
                        } else {
                            _testResult = "Fail";
                            _sMessage = pRtnMsg;

                            if (CheckExpectResult(pTestCase.Type, pTestCase.ExpectTestResult, pTestCase.ResultJson, _returnData, pRtnMsg, ref _testResult, ref _sMessage)) {
                                _checkExpect = true;
                            }
                        }

                    } else if (IsSetUnitTestCase(pTestCase.Type)) {
                        // Set Check Case
                        if (pRtnList != null) {
                            _returnData = ""; // set to empty (no data compare, no need to store return data)

                            // check Expect case
                            if (_testResult != "Fail") {
                                _checkExpect = CheckExpectResult(pTestCase.Type, pTestCase.ExpectTestResult, pTestCase.ResultJson, _returnData, pRtnMsg, ref _testResult, ref _sMessage);
                            }

                            // test case success
                            if (_testResult != "Fail") {
                                if (_checkExpect == false && pRtnMsg.ToUpper() != "" && !(new[] { "OK", "SUCCESS" }.Contains(pRtnMsg.ToUpper()))) {
                                    _testResult = "Fail";
                                    _sMessage = "Exception Error: ";
                                    _sMessage += (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "");
                                } else {
                                    _testResult = "Pass";

                                    if (_checkExpect == false) {
                                        _sMessage = "Test case is passed.";

                                        //// 1. check time limit at code if need, 2. expect case can't check the time limit
                                        //if (_checkDuration == true && pTestCase.wMaxSec > 0 && (pSw.ElapsedMilliseconds / 1000) > pTestCase.wMaxSec) {
                                        //    _sMessage += ", but time is longer than expected: " + (pSw.ElapsedMilliseconds / 1000).ToString() + "sec";
                                        //}
                                    }
                                }
                                // _sMessage += " (SP Return Error Code: " + pTestCase.wRtnErrCode.ToString() + " Error Message: " + pTestCase.wRtnMsg + ")";
                            }
                        } else {
                            _testResult = "Fail";
                            _sMessage = pRtnMsg;

                            if (CheckExpectResult(pTestCase.Type, pTestCase.ExpectTestResult, pTestCase.ResultJson, _returnData, pRtnMsg, ref _testResult, ref _sMessage)) {
                                _checkExpect = true;
                            }
                        }
                    } else {
                        _testResult = "Fail";
                        _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + "Invalid wType :" + pTestCase.Type;

                    }
                }
            } catch (Exception _ex) {
                _testResult = "Fail";
                _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + _ex.Message;
            }

            //_dtEnd = DateTime.Now.ToString(_datetimeformat); // include sp get result time
            DateTime dtEnd = DateTime.Now;
            if (_testResult == "Pass") {
                _rtnCode = 200;
            } else if (_testResult == "Fail") {
                _rtnCode = 400;

            }
            _testResultDtlModel = Func.GetTestResultObject(pGUIDForTestBatchNo,
                                    //DateTime.ParseExact(_dtStart, _datetimeformat, CultureInfo.InvariantCulture),
                                    //DateTime.ParseExact(_dtEnd, _datetimeformat, CultureInfo.InvariantCulture),
                                    dtStart, dtEnd,
                                    _elapsedMilliseconds,
                                    TestContext.CurrentContext.Test.ClassName,
                                    TestContext.CurrentContext.Test.MethodName, pTestCaseSeqNo, _inputJson, _returnData, _testResult, _sMessage, _rtnCode, _testRID, _resultLen);
            if (pTestResultList != null)
                pTestResultList.Add(_testResultDtlModel);

            SaveDB:
            //Save result to DB.
            if (pTestResultList != null) {
                if (pTestResultList.Count >= 10) {
                    if (Func.SaveTestResult(null, pTestResultList, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, "", "") == true) {
                        pTestResultList.Clear();
                    }
                }
            }

            return _testResultDtlModel;
        }

        public static bool CheckExpectResult(string pCaseType, string pExpectResult, string pResultExpect, string pResult, string pRtnMsg, ref string pTestResult, ref string pTestMessage) {
            bool _checkExpect_fn = false;
            bool _isExpectError = false;
            string _expectCheckType = "";
            string _expectResult = pExpectResult.Trim();

            if (pCaseType == "RESULT_CHECK" || _expectResult != "") {
                _checkExpect_fn = true;

                // Checking
                if (pCaseType == "RESULT_CHECK") {
                    // Compare Result
                    _expectCheckType = "Result";
                    if (pResult.Contains(pResultExpect)) {
                        pTestResult = "Pass";
                        _isExpectError = true;
                    } else {
                        pTestResult = "Fail";
                    }
                } else if (_expectResult != "Fail") {
                    // Compare Error Message
                    _expectCheckType = "Error";
                    if (pRtnMsg.Contains(_expectResult)) {
                        pTestResult = "Pass";
                        _isExpectError = true;
                    } else {
                        pTestResult = "Fail";
                    }
                } else if (_expectResult == "Fail") {
                    // Check Status
                    _expectCheckType = "Status";
                    if (pRtnMsg != "OK" && _expectResult == "Fail") {
                        pTestResult = "Pass";
                    } else if (pRtnMsg == "OK" && _expectResult == "Fail") {
                        pTestResult = "Fail";
                        _isExpectError = true;
                    }
                }

                if (pTestResult == "Pass") {
                    pTestMessage = string.Format("Expected Case: Pass, (matched with {0})", _expectCheckType);
                } else {
                    pTestMessage = string.Format("Expected Case: Fail, (not match with {0} - {1})", _expectCheckType, _expectResult.Substring(0, 100));
                }

                if (_isExpectError == false && pRtnMsg != "OK") {
                    pTestMessage = pTestMessage.Replace("Expected Case:", "Expected Case (?):");
                    pTestMessage += " (SP return error : " + pRtnMsg + ")";
                }
            }

            return _checkExpect_fn;
        }

        public static TestFlowResultDtlModel AddToTestFlowResult(object pRtnList, string pGUIDForTestBatchNo, Stopwatch pSw, int pTestCaseSeqNo, TestFlowCaseModel pTestCase, string pRtnMsg, bool pIsError,
                                                           Type pResultModel = null, List<TestFlowResultDtlModel> pTestResultList = null) {


            string _testResult = "";
            string _returnData = "";
            string _sMessage = "";
            string _inputJson = "";
            long? _testRID = null;
            long _elapsedMilliseconds = (pSw != null) ? pSw.ElapsedMilliseconds : 0;

            DateTime dtStart = DateTime.Now.AddMilliseconds(_elapsedMilliseconds * -1);

            TestFlowResultDtlModel _testResultDtlModel;
            TestStoreProcInfo _testSPInfo = new TestStoreProcInfo();

            _inputJson = (pTestCase == null) ? "No test data" : pTestCase.wParams;  // 有Test case record, 但 input json 可能係 empty
            _testRID = (pTestCase == null) ? 0 : (long?)pTestCase.RowID;

            try {
                if (pIsError || pRtnMsg != "OK") {
                    _sMessage = pRtnMsg;
                    _testResult = "Fail";
                } else {
                    _testResult = "Pass";
                    _sMessage = "Pass:" + pRtnMsg;
                    _returnData = JsonConvert.SerializeObject(pRtnList);
                }
            } catch (Exception _ex) {
                _testResult = "Fail";
                _sMessage = (pRtnMsg.Trim() != "" ? pRtnMsg + "; " : "") + _ex.Message;
            }

            DateTime dtEnd = DateTime.Now;
            _testResultDtlModel = Func.GetTestFlowResultObject(pGUIDForTestBatchNo, dtStart, dtEnd, dtEnd.Subtract(dtStart).Milliseconds, _inputJson, _returnData, _testResult, _sMessage, _testRID);
            if (pTestResultList != null)
                pTestResultList.Add(_testResultDtlModel);

            //Save result to DB.
            if (pTestResultList != null) {
                // flow test need to write result at each step, otherwise can't know which step fail when write result cash at last
                //if (pTestResultList.Count >= 10) {    
                if (Func.SaveTestFlowResult(null, pTestResultList, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, "", "") == true) {
                    if (Func.SaveTestFlowResultDtlCall(pTestResultList) == true) {
                        pTestResultList.Clear();
                    }
                }
                //}
            }

            return _testResultDtlModel;
        }

        public static TestFlowResultDtlModel GetTestFlowResultObject(string sTestBatchID, DateTime dtStart, DateTime dtEnd, int iDuration,
                                                             string sInputJson, string sOutputJson, string sTestResult, string sTestResultMessage, long? sTestRID = null) {
            TestFlowResultDtlModel testresult = new TestFlowResultDtlModel() {
                wProjectName = RollsMary.UnitTest.Global.TestInfo.Info().TestInfoDtl.Select(s => s.ProjectName).FirstOrDefault(),
                wTestBatchID = sTestBatchID,
                wTestFlowRID = sTestRID,
                wTestStartDt = dtStart,
                wTestEndDt = dtEnd,
                wDuration = iDuration,
                wTestResult = sTestResult,
                wCallCnt = 1,
                wFailCnt = (sTestResult == "Pass" ? 0 : 1),
                wPassCnt = (sTestResult == "Pass" ? 1 : 0),
                wTimestamp = DateTime.Now,
                // For DtlCall Table
                wError = (sTestResult == "Pass" ? "" : sTestResultMessage),
                wMsg = sTestResultMessage,
                wCode = (sTestResult == "Pass" ? 200 : 400),
                wInputJson = sInputJson,
                wResultJson = sOutputJson,
                wResultLen = sOutputJson.Length,
                wUrlPath = "",
                wLatency = (int)(dtEnd - dtStart).TotalMilliseconds,
                wGUID = ""
            };
            return testresult;

        }

        private static int GetObjectSize(object TestObject) {
            /*
            Calculates the lenght in bytes of an object and returns the size  
            */
            BinaryFormatter bf = new BinaryFormatter();
            MemoryStream ms = new MemoryStream();
            byte[] Array;
            bf.Serialize(ms, TestObject);
            Array = ms.ToArray();
            return Array.Length;
        }

        public static bool IsUnitTestCase(string pType) {
            // check reponse time, sp runnable
            bool _rtn = false;
            if (pType == "BASIC_CHECK" || pType == "RESULT_CHECK") {
                _rtn = true;
            }
            return _rtn;
        }

        public static bool IsBasicUnitTestCase(string pType) {
            // check reponse time, sp runnable
            bool _rtn = false;
            if (pType == "BASIC_CHECK") {
                _rtn = true;
            }
            return _rtn;
        }
        public static bool IsStructureTestCase(string pType) {
            // check sp structure match with result class model
            bool _rtn = false;
            if (pType == "STRUCTURE_CHECK") {
                _rtn = true;
            }
            return _rtn;
        }
        public static bool IsSetUnitTestCase(string pType) {
            // check reponse time, sp runnable
            bool _rtn = false;
            if (pType == "SET_CHECK") {
                _rtn = true;
            }
            return _rtn;
        }
        public static bool IsCompareUnitTestCase(string pType) {
            // check reponse time, sp runnable, result match
            bool _rtn = false;
            if (pType == "RESULT_CHECK") {
                _rtn = true;
            }
            return _rtn;
        }

        public static ActionType GetActionType(string pType) {
            ActionType _rtn = ActionType.NONE;
            if (pType == "I") {
                _rtn = ActionType.INSERT;
            } else if (pType == "U") {
                _rtn = ActionType.UPDATE;
            } else if (pType == "D") {
                _rtn = ActionType.DELETE;
            }
            return _rtn;
        }

        public static void DataCompare(string pGuid, TestFlowCaseModel pTestCaseModel, string pApplyKey, bool pIsContinueDataCompare, string pTestLogConnection, string pProjectName, ref string pRtnMsg) {
            bool rtnStatus = false;
            int _rtnErrCode = 0;
            string _rtnErrMsg = "";
            //string _applyKey = JsonConvert.SerializeObject(pSetKey);

            rtnStatus = SetKeyFlowTran(pGuid, pTestCaseModel.RowID, pTestCaseModel, pApplyKey, pProjectName, pTestLogConnection, ref _rtnErrCode, ref _rtnErrMsg);
            if (rtnStatus && pIsContinueDataCompare) {
                TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(pTestCaseModel.wParams);
                string _rtn = "";
                rtnStatus = SetKeyAndCompareTran(pGuid, pTestCaseModel, "", _rt.pDelayTime, pTestLogConnection, ref _rtn, ref _rtnErrCode, ref _rtnErrMsg);
                if (rtnStatus) {
                    pTestCaseModel.wRtnErrCode = 0;
                    pTestCaseModel.wRtnMsg = "OK";
                } else {
                    pTestCaseModel.wRtnErrCode = _rtnErrCode;
                    pTestCaseModel.wRtnMsg = _rtnErrMsg;
                }
                pRtnMsg = pTestCaseModel.wRtnMsg;

            } else if (!pIsContinueDataCompare) {
                rtnStatus = false;
                pTestCaseModel.wRtnErrCode = 990;
                pTestCaseModel.wRtnMsg = "Not to be Continue";
                pRtnMsg = pTestCaseModel.wRtnMsg;
            }
            //return rtnStatus;
        }

        public static bool isTerminateCase_Existed(string _className, string _methodName) {
            bool _isExisted = false;
            string _env = UnitTest.Data.Repository.GetTestEnvironment;
            string sConnectionString = System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString; // config from xxx.Data.Tests

            List<TestCaseTerminateInfo> _rsltList = new List<TestCaseTerminateInfo>();

            using (SqlConnection _sqlConn = new SqlConnection(sConnectionString)) {
                using (SqlCommand _sqlCmd = new SqlCommand()) {
                    // Open Connection
                    _sqlCmd.Connection = _sqlConn;

                    if (_sqlCmd.Connection.State != ConnectionState.Open)
                        _sqlCmd.Connection.Open();

                    // Set Command
                    string _srcModule = UnitTest.Data.Repository.GetClassModuleDict(_className);
                    /****** For Rollsmary.Data, Crm.Data 
                        1. Cut the 'Module' value from _className
                            eg. RollsMary.Data.Infos.Accounting.Tests.AccountingInfoTests -> Accounting  
                                CRM.Data.Infos.Booking.Tests.BookingInfoTests -> Booking
                        2. Cut the 'FunctionName' value From _methodName
                            eg. SetRoveTest -> SetRove, 
                                SetCashTransferRefundTest -> SetCashTransferRefund
                    *******/
                    _sqlCmd.CommandType = CommandType.Text;

                    if (_className.Contains("RollsMary.Data") || _className.Contains("CRM.Data")) {
                        _sqlCmd.CommandText = @"SELECT ISNULL(COUNT(*), 0) as wCount FROM Rollsmary.IntegrationTest_Rm r" +
                            @" WHERE r.Module= '" + _srcModule + "'" +
                            @" AND r.FunctionName = SUBSTRING('" + _methodName + "', 0, LEN('" + _methodName + "')-3) AND Status = 'T';";
                    }

                    _sqlCmd.Notification = null;

                    DataTable _tbl = new DataTable();
                    using (SqlDataReader _reader = _sqlCmd.ExecuteReader()) {
                        _tbl.Load(_reader);
                        _rsltList = _tbl.DataTableToList<TestCaseTerminateInfo>();
                    }
                }
            }

            if (_rsltList.First().wCount > 0) {
                _isExisted = true;
            }

            return _isExisted;
        }

    }
}
