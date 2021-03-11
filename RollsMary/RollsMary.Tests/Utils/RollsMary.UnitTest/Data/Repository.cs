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
        private static Dictionary<string, string> __classModule = new Dictionary<string, string>();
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
            SetClassModuleDict();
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

        public static void SetClassModuleDict() {
            // RollsMary.Data
            __classModule.Add("RollsMary.Data.Infos.Accounting.Tests.AccountingInfoTests", "Accounting");
            __classModule.Add("RollsMary.Data.Infos.Agent.Tests.AgentInfoTests", "Agent");
            __classModule.Add("RollsMary.Data.Infos.Base.Tests.BaseInfoTests", "Base");
            __classModule.Add("RollsMary.Data.Infos.BPlay.Tests.BPlayInfoTests", "BPlay");
            __classModule.Add("RollsMary.Data.Infos.Core.Tests.CoreInfoTests", "Core");
            __classModule.Add("RollsMary.Data.Infos.CreditControl.Tests.CreditControlInfoTests", "CreditControl");
            __classModule.Add("RollsMary.Data.Infos.EMI.Tests.EMIInfoTests", "EMI");
            __classModule.Add("RollsMary.Data.Infos.Enquiry.Tests.EnquiryInfoTests", "Enquiry");
            __classModule.Add("RollsMary.Data.Infos.Expense.Tests.ExpenseInfoTests", "Expense");
            __classModule.Add("RollsMary.Data.Infos.Foreign.Tests.ForeignInfoTests", "Foreign");
            __classModule.Add("RollsMary.Data.Infos.IVR.Tests.IVRInfoTests", "IVR");
            __classModule.Add("RollsMary.Data.Infos.Marker.Tests.MarkerInfoTests", "Marker");
            __classModule.Add("RollsMary.Data.Infos.Marketing.Tests.MarketingInfoTests", "Marketing");
            __classModule.Add("RollsMary.Data.Infos.Master.Tests.MasterInfoTests", "Master");
            __classModule.Add("RollsMary.Data.Infos.OpCentralDb.Tests.OpCentralInfoTests", "OpCentral");
            __classModule.Add("RollsMary.Data.Infos.Operate.Tests.OperateInfoTests", "Operate");
            __classModule.Add("RollsMary.Data.Infos.OperateDb.Tests.OperateDbInfoTests", "OperateDb");
            __classModule.Add("RollsMary.Data.Infos.OpWSDb.Tests.OpWSDbInfoTests", "OpWsDb");
            __classModule.Add("RollsMary.Data.Infos.Others.Tests.OthersInfoTests", "Others");
            __classModule.Add("RollsMary.Data.Infos.Place.Tests.PlaceInfoTests", "Place");
            __classModule.Add("RollsMary.Data.Infos.Poker.Tests.PokerInfoTests", "Poker");
            __classModule.Add("RollsMary.Data.Infos.Report.Tests.ReportInfoTests", "Report");
            __classModule.Add("RollsMary.Data.Infos.ReportOperateDb.Tests.ReportOperateDbInfoTests", "ReportOperateDb");
            __classModule.Add("RollsMary.Data.Infos.Rolling.Tests.RollingInfoTests", "Rolling");
            __classModule.Add("RollsMary.Data.Infos.Settlement.Tests.SettlementInfoTests", "Settlement");
            __classModule.Add("RollsMary.Data.Infos.SMS.Tests.SMSInfoTests", "SMS");
            __classModule.Add("RollsMary.Data.Infos.SMSOperateDb.Tests.SMSOperateDbInfoTests", "SMSOperateDb");
            __classModule.Add("RollsMary.Data.Infos.Store.Tests.StoreInfoTests", "Store");
            __classModule.Add("RollsMary.Data.Infos.Telebet.Tests.TelebetInfoTests", "Telebet");
            __classModule.Add("RollsMary.Data.Infos.UpdateClient.Tests.UpdateClientInfoTests", "UpdateClient");
            __classModule.Add("RollsMary.Data.Infos.VIP.Tests.VIPInfoTests", "VIP");
            __classModule.Add("RollsMary.Data.Infos.WebApi.Tests.WebApiInfoTests", "WebApi");
            __classModule.Add("RollsMary.Data.Infos.WebApiOperateDb.Tests.WebApiOperateDbInfoTests", "WebApiOperateDb");
            // Crm.Data
            __classModule.Add("CRM.Data.Infos.Agent.Tests.AgentInfoTests", "Agent");
            __classModule.Add("CRM.Data.Infos.Booking.Tests.BookingInfoTests", "Booking");
            __classModule.Add("CRM.Data.Infos.IM.Tests.IMInfoTests", "IM");
            __classModule.Add("CRM.Data.Infos.Inventory.Tests.InventoryInfoTests", "Inventory");
            __classModule.Add("CRM.Data.Infos.Marketing.Tests.MarketingInfoTests", "Marketing");
            __classModule.Add("CRM.Data.Infos.Master.Tests.MasterInfoTests", "Master");
            __classModule.Add("CRM.Data.Infos.Other.Tests.OtherInfoTests", "Other");
            __classModule.Add("CRM.Data.Infos.Share.Tests.ShareInfoTests", "Share");
            __classModule.Add("CRM.DataTests.Infos.Report.ReportInfoTest", "Report");
            // WebAPI
            __classModule.Add("RollsMary.WebAPI.BNU.Info.Tests.BNUv1Tests", "WebAPI_BNU");
            __classModule.Add("RollsMary.WebAPI.BTM.Info.Tests.BTMv1Tests", "WebAPI_BTM");
            __classModule.Add("RollsMary.WebAPI.CER.Info.Tests.CERv1Tests", "WebAPI_CER");
            __classModule.Add("RollsMary.WebAPI.CISCO.Info.Tests.CISCOv1Tests", "WebAPI_CISCO");
            __classModule.Add("RollsMary.WebAPI.CRM.Info.Tests.CRMv1Tests", "WebAPI_CRM");
            __classModule.Add("RollsMary.WebAPI.CRMDB.Info.Tests.CRMDBv1Tests", "WebAPI_CRMDB");
            __classModule.Add("RollsMary.WebAPI.EMI.Info.Tests.EMIv1Tests", "WebAPI_EMI");
            __classModule.Add("RollsMary.WebAPI.LIMO.Info.Tests.LIMOv1Tests", "WebAPI_LIMO");
            __classModule.Add("RollsMary.WebAPI.Lyncson.Info.Tests.Lyncsonv1Tests", "WebAPI_Lyncson");
            __classModule.Add("RollsMary.WebAPI.OPAPI.Info.Tests.OPAPIv1Tests", "WebAPI_OPAPI");
            __classModule.Add("RollsMary.WebAPI.POKER.Info.Tests.POKERv1Tests", "WebAPI_POKER");
            __classModule.Add("RollsMary.WebAPI.Route.Info.Tests.Routev1Tests", "WebAPI_Route");
            __classModule.Add("RollsMary.WebAPI.SC.Info.Tests.SCv1Tests", "WebAPI_SC");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.AccountAppv1Tests", "WebAPI_SUN_AccountApp");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.AgentAppv1Tests", "WebAPI_SUN_AgentApp");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.Agentv1Tests", "WebAPI_SUN_AGENT");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.AgentMDv1Tests", "WebAPI_SUN_AGENTMD");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.CreditAppv1Tests", "WebAPI_SUN_CREDITAPP");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.CreditControlv1Tests", "WebAPI_SUN_CreditControl");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.NonStandardLossNoticev1Tests", "WebAPI_SUN_NonStdLossNotice");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.PenaltyAppv1Tests", "WebAPI_SUN_PenaltyApp");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.PointAppv1Tests", "WebAPI_SUN_PointApp");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.ReturnedCommAppv1Tests", "WebAPI_SUN_ReturnCommApp");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.ShareAppv1Tests", "WebAPI_SUN_ShareApp");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.SpecificCommAppv1Tests", "WebAPI_SUN_SpecificCommApp");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.SUNv1Tests", "WebAPI_SUN");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.SUNCRMv1Tests", "WebAPI_SUN_CRM");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.SUNHRv1Tests", "WebAPI_SUN_HR");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.SUNMDv1Tests", "WebAPI_SUN_MD");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.SUNMDKPIv1Tests", "WebAPI_SUN_MDKPI");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.SUNTripv1Tests", "WebAPI_SUN_TRIP");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.SUNVIPv1Tests", "WebAPI_SUN_VIP");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.SUNMDv2Tests", "WebAPI_SUN_MD_V2");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.SUNv2Tests", "WebAPI_SUN_V2");
            __classModule.Add("RollsMary.WebAPI.SUN.Info.Tests.SUNMDv3Tests", "WebAPI_SUN_MD_V3");
            __classModule.Add("RollsMary.WebAPI.SUNKitchen.Info.Tests.SUNKitchenv1Tests", "WebAPI_SUNKitchen");
            __classModule.Add("RollsMary.WebAPI.TG.Info.Tests.SunTripv1Tests", "WebAPI_TG_SunTrip");
            __classModule.Add("RollsMary.WebAPI.TG.Info.Tests.TGv1Tests", "WebAPI_TG");
            __classModule.Add("RollsMary.WebAPI.UO.Info.Tests.UOv1Tests", "WebAPI_UO");
            __classModule.Add("RollsMary.WebAPI.YEALINK.Info.Tests.YEALINKv1Tests", "WebAPI_YEALINK");
        }

        public static string GetClassModuleDict(string _className) {
            string _module = "";
            try {
                _module = __classModule[_className];
            } catch {
                _module = "Unknown";
            }
            return _module;
        }
    }


}



