using System.Configuration;
using System.Data.SqlClient;
using Microsoft.Office.Interop.Excel;
using RollsMary.Data.Infos.Accounting;
using RollsMary.Data.Infos.Accounting.Tests;

using RollsMary.Data.Infos.Base;
using RollsMary.Data.Infos.Base.Tests;
using RollsMary.Data.Infos.BPlay;
using RollsMary.Data.Infos.BPlay.Tests;
using RollsMary.Data.Infos.Core;
using RollsMary.Data.Infos.Core.Tests;
using RollsMary.Data.Infos.CreditControl;
using RollsMary.Data.Infos.CreditControl.Tests;
using RollsMary.Data.Infos.EMI;
using RollsMary.Data.Infos.EMI.Tests;
using RollsMary.Data.Infos.Enquiry;
using RollsMary.Data.Infos.Enquiry.Tests;
using RollsMary.Data.Infos.Expense;
using RollsMary.Data.Infos.Expense.Tests;
using RollsMary.Data.Infos.Foreign;
using RollsMary.Data.Infos.Foreign.Tests;
using RollsMary.Data.Infos.IVR;
using RollsMary.Data.Infos.IVR.Tests;
using RollsMary.Data.Infos.Marker;
using RollsMary.Data.Infos.Marker.Tests;
using RollsMary.Data.Infos.Marketing;
using RollsMary.Data.Infos.Marketing.Tests;
using RollsMary.Data.Infos.Master;
using RollsMary.Data.Infos.Master.Tests;
using RollsMary.Data.Infos.OpCentralDb;
using RollsMary.Data.Infos.OpCentralDb.Tests;
using RollsMary.Data.Infos.Operate;
using RollsMary.Data.Infos.Operate.Tests;
using RollsMary.Data.Infos.OperateDb;
using RollsMary.Data.Infos.OperateDb.Tests;
using RollsMary.Data.Infos.Others;
using RollsMary.Data.Infos.Others.Tests;
using RollsMary.Data.Infos.Place;
using RollsMary.Data.Infos.Place.Tests;
using RollsMary.Data.Infos.Rolling;
using RollsMary.Data.Infos.Rolling.Tests;
using RollsMary.Data.Infos.Settlement;
using RollsMary.Data.Infos.Settlement.Tests;
using RollsMary.Data.Infos.SMS;
using RollsMary.Data.Infos.SMS.Tests;
using RollsMary.Data.Infos.SMSOperateDb;
using RollsMary.Data.Infos.SMSOperateDb.Tests;
using RollsMary.Data.Infos.Store;
using RollsMary.Data.Infos.Store.Tests;
using RollsMary.Data.Infos.Telebet;
using RollsMary.Data.Infos.Telebet.Tests;
using RollsMary.Data.Infos.UpdateClient;
using RollsMary.Data.Infos.UpdateClient.Tests;
using RollsMary.Data.Infos.VIP;
using RollsMary.Data.Infos.VIP.Tests;
using RollsMary.Data.Infos.OpWSDb;
using RollsMary.Data.Infos.OpWSDb.Tests;
using RollsMary.Data.Infos.ReportOperateDb;
using RollsMary.Data.Infos.ReportOperateDb.Tests;
using RollsMary.Data.Infos.WebApiOperateDb;
using RollsMary.Data.Infos.WebApiOperateDb.Tests;
using RollsMary.Data.Infos.Poker;
using RollsMary.Data.Infos.Poker.Tests;
using RollsMary.Data.Infos;
using RollsMary.Data.Infos.Tests;


//CRM

using CRM.Data.Infos.Booking;
using CRM.Data.Infos.Booking.Tests;
using CRM.Data.Infos.Inventory;
using CRM.Data.Infos.Inventory.Tests;
using CRMMarketingInfo = CRM.Data.Infos.Marketing.MarketingInfo;
using CRMMarketingInfoTests = CRM.Data.Infos.Marketing.Tests.MarketingInfoTests;
using CRMMasterInfo = CRM.Data.Infos.Master.MasterInfo;
using CRMMasterInfoTests = CRM.Data.Infos.Master.Tests.MasterInfoTests;
using CRM.Data.Infos.Other;
using CRM.Data.Infos.Other.Tests;
using CRMReportInfo = CRM.Data.Infos.Report.ReportInfo;
using CRMReportInfoTests = CRM.DataTests.Infos.Report.ReportInfoTest;

using CRM.Data.Infos.Share;
using CRM.Data.Infos.Share.Tests;
using CRMAgentInfo = CRM.Data.Infos.Agent.AgentInfo;
using CRMAgentInfoTests = CRM.Data.Infos.Agent.Tests.AgentInfoTests;


//using CRM.DataTests.Features;

using System;
using System.Collections.Generic;
using System.Data;
using System.Reflection;
using AgentInfo = RollsMary.Data.Infos.Agent.AgentInfo;
using AgentInfoTests = RollsMary.Data.Infos.Agent.Tests.AgentInfoTests;


namespace MissingUnitTestCases {
    public class GetMissingTestCase {
        public object width { get; private set; }
        private static Dictionary<string, string> __connectionStrDict = new Dictionary<string, string>();

        public void GetMissingUnitTestList() {
            // setup DB Connection
            string _dbStrName = ConfigurationManager.AppSettings["UNITTEST_CONNECTION_STR"];
            if (!string.IsNullOrEmpty(_dbStrName)) {
                try {
                    __connectionStrDict.Add("UNITTEST", ConfigurationManager.ConnectionStrings[_dbStrName].ConnectionString);
                } catch (Exception ex) {
                    //Due to parallel run, no need to handle
                    System.Diagnostics.Debug.WriteLine("###GetMissingUnitTestList: " + ex.Message);
                }
            }

            // Set Compare Class
            List<ClassesTest> lstClasses = new List<ClassesTest>();
            ClassesTest cls_Test = new ClassesTest();

            ClassesTest cls_AccountingInfo = new ClassesTest();
            cls_AccountingInfo.Project = "RollsMary";
            cls_AccountingInfo.ClassName = "AccountingInfo";
            cls_AccountingInfo.SourceClass = typeof(AccountingInfo);
            cls_AccountingInfo.TestingClass = typeof(AccountingInfoTests);
            lstClasses.Add(cls_AccountingInfo);

            ClassesTest cls_AgentInfo = new ClassesTest();
            cls_AgentInfo.Project = "RollsMary";
            cls_AgentInfo.ClassName = "AgentInfo";
            cls_AgentInfo.SourceClass = typeof(AgentInfo);
            cls_AgentInfo.TestingClass = typeof(AgentInfoTests);
            lstClasses.Add(cls_AgentInfo);

            ClassesTest clsBaseInfo = new ClassesTest();
            clsBaseInfo.Project = "RollsMary";
            clsBaseInfo.ClassName = "BaseInfo";
            clsBaseInfo.SourceClass = typeof(BaseInfo);
            clsBaseInfo.TestingClass = typeof(BaseInfoTests);
            lstClasses.Add(clsBaseInfo);


            ClassesTest cls_BPlayInfo = new ClassesTest();
            cls_BPlayInfo.Project = "RollsMary";
            cls_BPlayInfo.ClassName = "BPlayInfo";
            cls_BPlayInfo.SourceClass = typeof(BPlayInfo);
            cls_BPlayInfo.TestingClass = typeof(BPlayInfoTests);
            lstClasses.Add(cls_BPlayInfo);

            ClassesTest clsCoreInfo = new ClassesTest();
            clsCoreInfo.Project = "RollsMary";
            clsCoreInfo.ClassName = "CoreInfo";
            clsCoreInfo.SourceClass = typeof(CoreInfo);
            clsCoreInfo.TestingClass = typeof(CoreInfoTests);
            lstClasses.Add(clsCoreInfo);

            ClassesTest clsCreditControlInfo = new ClassesTest();
            clsCreditControlInfo.Project = "RollsMary";
            clsCreditControlInfo.ClassName = "CreditControlInfo";
            clsCreditControlInfo.SourceClass = typeof(CreditControlInfo);
            clsCreditControlInfo.TestingClass = typeof(CreditControlInfoTests);
            lstClasses.Add(clsCreditControlInfo);

            ClassesTest clsEMIInfo = new ClassesTest();
            clsEMIInfo.Project = "RollsMary";
            clsEMIInfo.ClassName = "EMIInfo";
            clsEMIInfo.SourceClass = typeof(EMIInfo);
            clsEMIInfo.TestingClass = typeof(EMIInfoTests);
            lstClasses.Add(clsEMIInfo);


            ClassesTest clsEnquiryInfo = new ClassesTest();
            clsEnquiryInfo.Project = "RollsMary";
            clsEnquiryInfo.ClassName = "EnquiryInfo";
            clsEnquiryInfo.SourceClass = typeof(EnquiryInfo);
            clsEnquiryInfo.TestingClass = typeof(EnquiryInfoTests);
            lstClasses.Add(clsEnquiryInfo);


            ClassesTest clsExpenseInfo = new ClassesTest();
            clsExpenseInfo.Project = "RollsMary";
            clsExpenseInfo.ClassName = "ExpenseInfo";
            clsExpenseInfo.SourceClass = typeof(ExpenseInfo);
            clsExpenseInfo.TestingClass = typeof(ExpenseInfoTests);
            lstClasses.Add(clsExpenseInfo);


            ClassesTest clsForeignInfo = new ClassesTest();
            clsForeignInfo.Project = "RollsMary";
            clsForeignInfo.ClassName = "ForeignInfo";
            clsForeignInfo.SourceClass = typeof(ForeignInfo);
            clsForeignInfo.TestingClass = typeof(ForeignInfoTests);
            lstClasses.Add(clsForeignInfo);


            ClassesTest clsIVRInfo = new ClassesTest();
            clsIVRInfo.Project = "RollsMary";
            clsIVRInfo.ClassName = "IVRInfo";
            clsIVRInfo.SourceClass = typeof(IVRInfo);
            clsIVRInfo.TestingClass = typeof(IVRInfoTests);
            lstClasses.Add(clsIVRInfo);


            ClassesTest clsMarkerInfo = new ClassesTest();
            clsMarkerInfo.Project = "RollsMary";
            clsMarkerInfo.ClassName = "MarkerInfo";
            clsMarkerInfo.SourceClass = typeof(MarkerInfo);
            clsMarkerInfo.TestingClass = typeof(MarkerInfoTests);
            lstClasses.Add(clsMarkerInfo);


            ClassesTest clsMarketingInfo = new ClassesTest();
            clsMarketingInfo.Project = "RollsMary";
            clsMarketingInfo.ClassName = "MarketingInfo";
            clsMarketingInfo.SourceClass = typeof(MarketingInfo);
            clsMarketingInfo.TestingClass = typeof(MarketingInfoTests);
            lstClasses.Add(clsMarketingInfo);


            ClassesTest clsMasterInfo = new ClassesTest();
            clsMasterInfo.Project = "RollsMary";
            clsMasterInfo.ClassName = "MasterInfo";
            clsMasterInfo.SourceClass = typeof(MasterInfo);
            clsMasterInfo.TestingClass = typeof(MasterInfoTests);
            lstClasses.Add(clsMasterInfo);


            ClassesTest clsOpCentralInfo = new ClassesTest();
            clsOpCentralInfo.Project = "RollsMary";
            clsOpCentralInfo.ClassName = "OpCentralInfo";
            clsOpCentralInfo.SourceClass = typeof(OpCentralInfo);
            clsOpCentralInfo.TestingClass = typeof(OpCentralInfoTests);
            lstClasses.Add(clsOpCentralInfo);


            ClassesTest clsOperateInfo = new ClassesTest();
            clsOperateInfo.Project = "RollsMary";
            clsOperateInfo.ClassName = "OperateInfo";
            clsOperateInfo.SourceClass = typeof(OperateInfo);
            clsOperateInfo.TestingClass = typeof(OperateInfoTests);
            lstClasses.Add(clsOperateInfo);


            ClassesTest clsOperateDbInfo = new ClassesTest();
            clsOperateDbInfo.Project = "RollsMary";
            clsOperateDbInfo.ClassName = "OperateDbInfo";
            clsOperateDbInfo.SourceClass = typeof(OperateDbInfo);
            clsOperateDbInfo.TestingClass = typeof(OperateDbInfoTests);
            lstClasses.Add(clsOperateDbInfo);


            ClassesTest clsOthersInfo = new ClassesTest();
            clsOthersInfo.Project = "RollsMary";
            clsOthersInfo.ClassName = "OthersInfo";
            clsOthersInfo.SourceClass = typeof(OthersInfo);
            clsOthersInfo.TestingClass = typeof(OthersInfoTests);
            lstClasses.Add(clsOthersInfo);


            ClassesTest clsPlaceInfo = new ClassesTest();
            clsPlaceInfo.Project = "RollsMary";
            clsPlaceInfo.ClassName = "PlaceInfo";
            clsPlaceInfo.SourceClass = typeof(PlaceInfo);
            clsPlaceInfo.TestingClass = typeof(PlaceInfoTests);
            lstClasses.Add(clsPlaceInfo);


            ClassesTest clsRollingInfo = new ClassesTest();
            clsRollingInfo.Project = "RollsMary";
            clsRollingInfo.ClassName = "RollingInfo";
            clsRollingInfo.SourceClass = typeof(RollingInfo);
            clsRollingInfo.TestingClass = typeof(RollingInfoTests);
            lstClasses.Add(clsRollingInfo);


            ClassesTest clsSettlementInfo = new ClassesTest();
            clsSettlementInfo.Project = "RollsMary";
            clsSettlementInfo.ClassName = "SettlementInfo";
            clsSettlementInfo.SourceClass = typeof(SettlementInfo);
            clsSettlementInfo.TestingClass = typeof(SettlementInfoTests);
            lstClasses.Add(clsSettlementInfo);


            ClassesTest clsSMSInfo = new ClassesTest();
            clsSMSInfo.Project = "RollsMary";
            clsSMSInfo.ClassName = "SMSInfo";
            clsSMSInfo.SourceClass = typeof(SMSInfo);
            clsSMSInfo.TestingClass = typeof(SMSInfoTests);
            lstClasses.Add(clsSMSInfo);


            ClassesTest clsSMSOperateDbInfo = new ClassesTest();
            clsSMSOperateDbInfo.Project = "RollsMary";
            clsSMSOperateDbInfo.ClassName = "SMSOperateDbInfo";
            clsSMSOperateDbInfo.SourceClass = typeof(SMSOperateDbInfo);
            clsSMSOperateDbInfo.TestingClass = typeof(SMSOperateDbInfoTests);
            lstClasses.Add(clsSMSOperateDbInfo);


            ClassesTest clsStoreInfo = new ClassesTest();
            clsStoreInfo.Project = "RollsMary";
            clsStoreInfo.ClassName = "StoreInfo";
            clsStoreInfo.SourceClass = typeof(StoreInfo);
            clsStoreInfo.TestingClass = typeof(StoreInfoTests);
            lstClasses.Add(clsStoreInfo);


            ClassesTest clsTelebetInfo = new ClassesTest();
            clsTelebetInfo.Project = "RollsMary";
            clsTelebetInfo.ClassName = "TelebetInfo";
            clsTelebetInfo.SourceClass = typeof(TelebetInfo);
            clsTelebetInfo.TestingClass = typeof(TelebetInfoTests);
            lstClasses.Add(clsTelebetInfo);


            ClassesTest clsUpdateClientInfo = new ClassesTest();
            clsUpdateClientInfo.Project = "RollsMary";
            clsUpdateClientInfo.ClassName = "UpdateClientInfo";
            clsUpdateClientInfo.SourceClass = typeof(UpdateClientInfo);
            clsUpdateClientInfo.TestingClass = typeof(UpdateClientInfoTests);
            lstClasses.Add(clsUpdateClientInfo);


            ClassesTest clsVIPInfo = new ClassesTest();
            clsVIPInfo.Project = "RollsMary";
            clsVIPInfo.ClassName = "VIPInfo";
            clsVIPInfo.SourceClass = typeof(VIPInfo);
            clsVIPInfo.TestingClass = typeof(VIPInfoTests);
            lstClasses.Add(clsVIPInfo);

            cls_Test = new ClassesTest();
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "ReportInfo";
            cls_Test.SourceClass = typeof(ReportInfo);
            cls_Test.TestingClass = typeof(ReportInfoTests);
            lstClasses.Add(cls_Test);

            cls_Test = new ClassesTest();
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "OpWsDbInfo";
            cls_Test.SourceClass = typeof(OpWSDbInfo);
            cls_Test.TestingClass = typeof(OpWSDbInfoTests);
            lstClasses.Add(cls_Test);

            cls_Test = new ClassesTest();
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "ReportOperateDbInfo";
            cls_Test.SourceClass = typeof(ReportOperateDbInfo);
            cls_Test.TestingClass = typeof(ReportOperateDbInfoTests);
            lstClasses.Add(cls_Test);

            cls_Test = new ClassesTest();
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebApiOperateDbInfo";
            cls_Test.SourceClass = typeof(WebApiOperateDbInfo);
            cls_Test.TestingClass = typeof(WebApiOperateDbInfoTests);
            lstClasses.Add(cls_Test);

            cls_Test = new ClassesTest();
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "PokerInfo";
            cls_Test.SourceClass = typeof(PokerInfo);
            cls_Test.TestingClass = typeof(PokerInfoTests);
            lstClasses.Add(cls_Test);

            /* OperateSMSDb No File
            cls_Test = new ClassesTest();
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "OperateSMSDbInfo";
            cls_Test.SourceClass = typeof(OperateSMSDbInfo);
            cls_Test.TestingClass = typeof(OperateSMSDbInfoTests);
            lstClasses.Add(cls_Test);
            */


            // CRM
            //--------------------------------------------------------------------------------
            cls_Test = new ClassesTest();
            cls_Test.Project = "CRM";
            cls_Test.ClassName = "AgentInfo";
            cls_Test.SourceClass = typeof(CRMAgentInfo);
            cls_Test.TestingClass = typeof(CRMAgentInfoTests);
            lstClasses.Add(cls_Test);

            cls_Test = new ClassesTest();
            cls_Test.Project = "CRM";
            cls_Test.ClassName = "BookingInfo";
            cls_Test.SourceClass = typeof(BookingInfo);
            cls_Test.TestingClass = typeof(BookingInfoTests);
            lstClasses.Add(cls_Test);

            cls_Test = new ClassesTest();
            cls_Test.Project = "CRM";
            cls_Test.ClassName = "InventoryInfo";
            cls_Test.SourceClass = typeof(InventoryInfo);
            cls_Test.TestingClass = typeof(InventoryInfoTests);
            lstClasses.Add(cls_Test);

            cls_Test = new ClassesTest();
            cls_Test.Project = "CRM";
            cls_Test.ClassName = "MarketingInfo";
            cls_Test.SourceClass = typeof(CRMMarketingInfo);
            cls_Test.TestingClass = typeof(CRMMarketingInfoTests);
            lstClasses.Add(cls_Test);

            cls_Test = new ClassesTest();
            cls_Test.Project = "CRM";
            cls_Test.ClassName = "MasterInfo";
            cls_Test.SourceClass = typeof(CRMMasterInfo);
            cls_Test.TestingClass = typeof(CRMMasterInfoTests);
            lstClasses.Add(cls_Test);

            cls_Test = new ClassesTest();
            cls_Test.Project = "CRM";
            cls_Test.ClassName = "OtherInfo";
            cls_Test.SourceClass = typeof(OtherInfo);
            cls_Test.TestingClass = typeof(OtherInfoTests);
            lstClasses.Add(cls_Test);

            cls_Test = new ClassesTest();
            cls_Test.Project = "CRM";
            cls_Test.ClassName = "ReportInfo";
            cls_Test.SourceClass = typeof(CRMReportInfo);
            cls_Test.TestingClass = typeof(CRMReportInfoTests);
            lstClasses.Add(cls_Test);


            cls_Test = new ClassesTest();
            cls_Test.Project = "CRM";
            cls_Test.ClassName = "ShareInfo";
            cls_Test.SourceClass = typeof(ShareInfo);
            cls_Test.TestingClass = typeof(ShareInfoTests);
            lstClasses.Add(cls_Test);



            //--------------------------------------------------------------------------


            System.Data.DataTable dtMissTest = new System.Data.DataTable();
            MethodInfo[] sourceMethods = null;
            MethodInfo[] desMethods;
            string getUnitTestProject = ""; // marco use to get unit test method list
            string getUnitTestMethodList = ""; // marco use to get unit test method list
            //string getUnitTestProject = "Rollsmary"; // marco use to get unit test method list
            //string getUnitTestMethodList = "Report" + "Info"; // marco use to get unit test method list
            foreach (ClassesTest classTesting in lstClasses) {
                if (getUnitTestMethodList != "" && classTesting.Project.ToString() != getUnitTestProject && classTesting.ClassName.ToString() != getUnitTestMethodList) {
                    continue;
                }

                sourceMethods = GetMethods(classTesting.SourceClass);
                desMethods = GetMethods(classTesting.TestingClass);
                System.Data.DataTable dtMissTest_new = new System.Data.DataTable();
                DataView view = null;

                if (getUnitTestMethodList == "") {
                    dtMissTest_new = GetMissingUnitTestTable(sourceMethods, desMethods, classTesting.Project, classTesting.ClassName);
                    view = dtMissTest_new.DefaultView;
                    view.Sort = "MissingUnitTests ASC";
                } else {
                    dtMissTest_new = GetUnitTestList(desMethods, classTesting.Project, classTesting.ClassName);
                    view = dtMissTest_new.DefaultView;
                }

                System.Data.DataTable sortedTable = view.ToTable();

                sortedTable.Rows.Add("", "");

                dtMissTest.Merge(sortedTable, false, MissingSchemaAction.Add);
            }


            DataSet ds = new DataSet();
            ds.Tables.Add(dtMissTest);
            //ExportToExcel(ds);
            InsertToDb(ds);
        }

        private MethodInfo[] GetMethods(Type myType) {
            //Type myType = (typeof(BaseInfo));
            MethodInfo[] methodInfos = myType
                           .GetMethods(BindingFlags.Public | BindingFlags.Instance);
            return methodInfos;
        }

        private bool ExistsMethod(MethodInfo[] methodArray, string methodName) {
            //Type myType = (typeof(BaseInfo));
            bool exists = false;
            for (int i = 0; i < methodArray.Length; i++) {
                MethodInfo desMethodInfo = (MethodInfo)methodArray[i];
                string desName = desMethodInfo.Name.Replace("Test", "");
                if (desName == methodName) {
                    exists = true;
                }
            }
            return exists;
        }

        private System.Data.DataTable GetMissingUnitTestTable(MethodInfo[] sourceMethods, MethodInfo[] desMethods, string testProject, string testClassName) {

            System.Data.DataTable DT = new System.Data.DataTable();

            DT.Columns.Add("ProjectName");
            DT.Columns.Add("ClassNames");
            DT.Columns.Add("Tag");
            DT.Columns.Add("MissingUnitTests");
            string tag = "";
            for (int i = 0; i < sourceMethods.Length; i++) {
                MethodInfo srcMethods = (MethodInfo)sourceMethods[i];
                //  rtbSource.Text += "\n" + myMethodInfo.Name;

                if (!ExistsMethod(desMethods, srcMethods.Name)) {
                    //rtbMissing.Text += "\n" + srcMethods.Name;
                    if (srcMethods.Name.Contains("Get")) {
                        tag = "Get";
                    } else if (srcMethods.Name.Contains("Set")) {
                        tag = "Set";
                    } else {
                        tag = "Other";
                    }
                    DT.Rows.Add(testProject, testClassName, tag, srcMethods.Name);
                }

            }

            return DT;

        }

        private System.Data.DataTable GetUnitTestList(MethodInfo[] desMethods, string testProject, string testClassName) {
            // marco use to get unit test method list
            System.Data.DataTable DT = new System.Data.DataTable();

            DT.Columns.Add("ProjectName");
            DT.Columns.Add("ClassNames");
            DT.Columns.Add("Tag");
            DT.Columns.Add("MissingUnitTests");
            DT.Columns.Add("EXEC");
            string tag = "";
            for (int i = 0; i < desMethods.Length; i++) {
                MethodInfo srcMethods = (MethodInfo)desMethods[i];
                DT.Rows.Add(testClassName, tag, srcMethods.Name.Replace("Test", ""),
                    "EXEC [util].[UnitTest_AddCheckStructure] 'Rollsmary', '', '" + srcMethods.Name.Replace("Test", "") + "', '', '" + testClassName.Replace("Info", "") + "', 'RPT', 'N', 'Y'"

                );
            }
            return DT;

        }

        public void ExportToExcel(DataSet dataSet) {
            Microsoft.Office.Interop.Excel.Application xlApp = new Microsoft.Office.Interop.Excel.Application();
            Workbooks workbooks = xlApp.Workbooks;
            Workbook workBook = workbooks.Add(XlWBATemplate.xlWBATWorksheet);
            Worksheet workSheet = (Worksheet)workBook.Worksheets[1];
            Microsoft.Office.Interop.Excel.Range oRange = null;
            oRange = (Microsoft.Office.Interop.Excel.Range)workSheet.Rows[1];
            oRange.Font.Bold = true;

            int sheetRowNumber = 1;
            for (int k = 0; k < dataSet.Tables.Count; k++) {
                int rowNumber = dataSet.Tables[k].Rows.Count;
                int columnNumber = dataSet.Tables[k].Columns.Count;
                for (int i = 1; i < dataSet.Tables[k].Columns.Count + 1; i++) {

                    workSheet.Cells[sheetRowNumber, i] = dataSet.Tables[k].Columns[i - 1].ColumnName;
                }
                sheetRowNumber = sheetRowNumber + 1;//header
                for (int c = 0; c < rowNumber; c++) {
                    for (int j = 0; j < columnNumber; j++) {

                        workSheet.Cells[sheetRowNumber + c, j + 1] = dataSet.Tables[k].Rows[c].ItemArray[j];
                    }
                }

                sheetRowNumber = sheetRowNumber + rowNumber + 2;
            }
            workSheet.Columns.AutoFit();
            xlApp.Visible = true;//Whether to open the Excel file

        }

        public void InsertToDb(DataSet dataSet) {
            string vProcessKey = DateTime.Now.ToString("yyyyMMdd-HHmmss");
            DateTime vCurrDt = DateTime.Now;
            string vProject = "";
            string vClassName = "";
            string vFunctionType = "";
            string vFuncthionName = "";

            // open DB connection
            SqlConnection _sqlConn = new SqlConnection(__connectionStrDict["UNITTEST"]);
            SqlCommand _sqlCmd = new SqlCommand("spa.UnitTest_AddSearchMissing", _sqlConn);
            _sqlCmd.CommandType = CommandType.StoredProcedure;
            _sqlConn.Open();

            // Run sp to insert record
            try {
                for (int k = 0; k < dataSet.Tables.Count; k++) {
                    int rowNumber = dataSet.Tables[k].Rows.Count;
                    for (int c = 0; c < rowNumber; c++) {
                        vProject = dataSet.Tables[k].Rows[c].ItemArray[0].ToString();
                        vClassName = dataSet.Tables[k].Rows[c].ItemArray[1].ToString();
                        vFunctionType = dataSet.Tables[k].Rows[c].ItemArray[2].ToString();
                        vFuncthionName = dataSet.Tables[k].Rows[c].ItemArray[3].ToString();

                        if (vClassName != "") {
                            _sqlCmd.Parameters.Clear();
                            _sqlCmd.Parameters.Add("@pProcessKey", SqlDbType.VarChar).Value = vProcessKey;
                            _sqlCmd.Parameters.Add("@pProject", SqlDbType.VarChar).Value = vProject;
                            _sqlCmd.Parameters.Add("@pClassName", SqlDbType.VarChar).Value = vClassName;
                            _sqlCmd.Parameters.Add("@pFunctionType", SqlDbType.VarChar).Value = vFunctionType;
                            _sqlCmd.Parameters.Add("@pFunctionName", SqlDbType.VarChar).Value = vFuncthionName;
                            _sqlCmd.Parameters.Add("@pRecType", SqlDbType.VarChar).Value = "MISSING";
                            _sqlCmd.Parameters.Add("@pStatus", SqlDbType.VarChar).Value = "";
                            _sqlCmd.Parameters.Add("@pRemark", SqlDbType.NVarChar).Value = "";
                            _sqlCmd.Parameters.Add("@pUpdDt", SqlDbType.DateTime).Value = vCurrDt;
                            _sqlCmd.ExecuteNonQuery();
                        }
                    }


                }
            } catch (Exception _ex) {
                throw;
            }

        }
    }
}
