using Microsoft.Office.Interop.Excel;
using RollsMary.Data.Infos.Accounting;
using RollsMary.Data.Infos.Accounting.Tests;
using RollsMary.Data.Infos.Agent;
using RollsMary.Data.Infos.Agent.Tests;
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
using System;
using System.Collections.Generic;
using System.Data;
using System.Reflection;

namespace MissingUnitTestCases {
    public class GetMissingTestCase {
        public object width { get; private set; }

        public void GetMissingUnitTestList() {


            List<ClassesTest> lstClasses = new List<ClassesTest>();

            ClassesTest cls_AccountingInfo = new ClassesTest();
            cls_AccountingInfo.ClassName = "AccountingInfo";
            cls_AccountingInfo.SourceClass = typeof(AccountingInfo);
            cls_AccountingInfo.TestingClass = typeof(AccountingInfoTests);
            lstClasses.Add(cls_AccountingInfo);

            ClassesTest cls_AgentInfo = new ClassesTest();
            cls_AgentInfo.ClassName = "AgentInfo";
            cls_AgentInfo.SourceClass = typeof(AgentInfo);
            cls_AgentInfo.TestingClass = typeof(AgentInfoTests);
            lstClasses.Add(cls_AgentInfo);

            ClassesTest clsBaseInfo = new ClassesTest();
            clsBaseInfo.ClassName = "BaseInfo";
            clsBaseInfo.SourceClass = typeof(BaseInfo);
            clsBaseInfo.TestingClass = typeof(BaseInfoTests);
            lstClasses.Add(clsBaseInfo);


            ClassesTest cls_BPlayInfo = new ClassesTest();
            cls_BPlayInfo.ClassName = "BPlayInfo";
            cls_BPlayInfo.SourceClass = typeof(BPlayInfo);
            cls_BPlayInfo.TestingClass = typeof(BPlayInfoTests);
            lstClasses.Add(cls_BPlayInfo);

            ClassesTest clsCoreInfo = new ClassesTest();
            clsCoreInfo.ClassName = "CoreInfo";
            clsCoreInfo.SourceClass = typeof(CoreInfo);
            clsCoreInfo.TestingClass = typeof(CoreInfoTests);
            lstClasses.Add(clsCoreInfo);

            ClassesTest clsCreditControlInfo = new ClassesTest();
            clsCreditControlInfo.ClassName = "CreditControlInfo";
            clsCreditControlInfo.SourceClass = typeof(CreditControlInfo);
            clsCreditControlInfo.TestingClass = typeof(CreditControlInfoTests);
            lstClasses.Add(clsCreditControlInfo);

            ClassesTest clsEMIInfo = new ClassesTest();
            clsEMIInfo.ClassName = "EMIInfo";
            clsEMIInfo.SourceClass = typeof(EMIInfo);
            clsEMIInfo.TestingClass = typeof(EMIInfoTests);
            lstClasses.Add(clsEMIInfo);


            ClassesTest clsEnquiryInfo = new ClassesTest();
            clsEnquiryInfo.ClassName = "EnquiryInfo";
            clsEnquiryInfo.SourceClass = typeof(EnquiryInfo);
            clsEnquiryInfo.TestingClass = typeof(EnquiryInfoTests);
            lstClasses.Add(clsEnquiryInfo);


            ClassesTest clsExpenseInfo = new ClassesTest();
            clsExpenseInfo.ClassName = "ExpenseInfo";
            clsExpenseInfo.SourceClass = typeof(ExpenseInfo);
            clsExpenseInfo.TestingClass = typeof(ExpenseInfoTests);
            lstClasses.Add(clsExpenseInfo);


            ClassesTest clsForeignInfo = new ClassesTest();
            clsForeignInfo.ClassName = "ForeignInfo";
            clsForeignInfo.SourceClass = typeof(ForeignInfo);
            clsForeignInfo.TestingClass = typeof(ForeignInfoTests);
            lstClasses.Add(clsForeignInfo);


            ClassesTest clsIVRInfo = new ClassesTest();
            clsIVRInfo.ClassName = "IVRInfo";
            clsIVRInfo.SourceClass = typeof(IVRInfo);
            clsIVRInfo.TestingClass = typeof(IVRInfoTests);
            lstClasses.Add(clsIVRInfo);


            ClassesTest clsMarkerInfo = new ClassesTest();
            clsMarkerInfo.ClassName = "MarkerInfo";
            clsMarkerInfo.SourceClass = typeof(MarkerInfo);
            clsMarkerInfo.TestingClass = typeof(MarkerInfoTests);
            lstClasses.Add(clsMarkerInfo);


            ClassesTest clsMarketingInfo = new ClassesTest();
            clsMarketingInfo.ClassName = "MarketingInfo";
            clsMarketingInfo.SourceClass = typeof(MarketingInfo);
            clsMarketingInfo.TestingClass = typeof(MarketingInfoTests);
            lstClasses.Add(clsMarketingInfo);


            ClassesTest clsMasterInfo = new ClassesTest();
            clsMasterInfo.ClassName = "MasterInfo";
            clsMasterInfo.SourceClass = typeof(MasterInfo);
            clsMasterInfo.TestingClass = typeof(MasterInfoTests);
            lstClasses.Add(clsMasterInfo);


            ClassesTest clsOpCentralInfo = new ClassesTest();
            clsOpCentralInfo.ClassName = "OpCentralInfo";
            clsOpCentralInfo.SourceClass = typeof(OpCentralInfo);
            clsOpCentralInfo.TestingClass = typeof(OpCentralInfoTests);
            lstClasses.Add(clsOpCentralInfo);


            ClassesTest clsOperateInfo = new ClassesTest();
            clsOperateInfo.ClassName = "OperateInfo";
            clsOperateInfo.SourceClass = typeof(OperateInfo);
            clsOperateInfo.TestingClass = typeof(OperateInfoTests);
            lstClasses.Add(clsOperateInfo);


            ClassesTest clsOperateDbInfo = new ClassesTest();
            clsOperateDbInfo.ClassName = "OperateDbInfo";
            clsOperateDbInfo.SourceClass = typeof(OperateDbInfo);
            clsOperateDbInfo.TestingClass = typeof(OperateDbInfoTests);
            lstClasses.Add(clsOperateDbInfo);


            ClassesTest clsOthersInfo = new ClassesTest();
            clsOthersInfo.ClassName = "OthersInfo";
            clsOthersInfo.SourceClass = typeof(OthersInfo);
            clsOthersInfo.TestingClass = typeof(OthersInfoTests);
            lstClasses.Add(clsOthersInfo);


            ClassesTest clsPlaceInfo = new ClassesTest();
            clsPlaceInfo.ClassName = "PlaceInfo";
            clsPlaceInfo.SourceClass = typeof(PlaceInfo);
            clsPlaceInfo.TestingClass = typeof(PlaceInfoTests);
            lstClasses.Add(clsPlaceInfo);


            ClassesTest clsRollingInfo = new ClassesTest();
            clsRollingInfo.ClassName = "RollingInfo";
            clsRollingInfo.SourceClass = typeof(RollingInfo);
            clsRollingInfo.TestingClass = typeof(RollingInfoTests);
            lstClasses.Add(clsRollingInfo);


            ClassesTest clsSettlementInfo = new ClassesTest();
            clsSettlementInfo.ClassName = "SettlementInfo";
            clsSettlementInfo.SourceClass = typeof(SettlementInfo);
            clsSettlementInfo.TestingClass = typeof(SettlementInfoTests);
            lstClasses.Add(clsSettlementInfo);


            ClassesTest clsSMSInfo = new ClassesTest();
            clsSMSInfo.ClassName = "SMSInfo";
            clsSMSInfo.SourceClass = typeof(SMSInfo);
            clsSMSInfo.TestingClass = typeof(SMSInfoTests);
            lstClasses.Add(clsSMSInfo);


            ClassesTest clsSMSOperateDbInfo = new ClassesTest();
            clsSMSOperateDbInfo.ClassName = "SMSOperateDbInfo";
            clsSMSOperateDbInfo.SourceClass = typeof(SMSOperateDbInfo);
            clsSMSOperateDbInfo.TestingClass = typeof(SMSOperateDbInfoTests);
            lstClasses.Add(clsSMSOperateDbInfo);


            ClassesTest clsStoreInfo = new ClassesTest();
            clsStoreInfo.ClassName = "StoreInfo";
            clsStoreInfo.SourceClass = typeof(StoreInfo);
            clsStoreInfo.TestingClass = typeof(StoreInfoTests);
            lstClasses.Add(clsStoreInfo);


            ClassesTest clsTelebetInfo = new ClassesTest();
            clsTelebetInfo.ClassName = "TelebetInfo";
            clsTelebetInfo.SourceClass = typeof(TelebetInfo);
            clsTelebetInfo.TestingClass = typeof(TelebetInfoTests);
            lstClasses.Add(clsTelebetInfo);


            ClassesTest clsUpdateClientInfo = new ClassesTest();
            clsUpdateClientInfo.ClassName = "UpdateClientInfo";
            clsUpdateClientInfo.SourceClass = typeof(UpdateClientInfo);
            clsUpdateClientInfo.TestingClass = typeof(UpdateClientInfoTests);
            lstClasses.Add(clsUpdateClientInfo);


            ClassesTest clsVIPInfo = new ClassesTest();
            clsVIPInfo.ClassName = "VIPInfo";
            clsVIPInfo.SourceClass = typeof(VIPInfo);
            clsVIPInfo.TestingClass = typeof(VIPInfoTests);
            lstClasses.Add(clsVIPInfo);





            System.Data.DataTable dtMissTest = new System.Data.DataTable();
            MethodInfo[] sourceMethods = null;
            MethodInfo[] desMethods;
            foreach (ClassesTest classTesting in lstClasses) {
                sourceMethods = GetMethods(classTesting.SourceClass);
                desMethods = GetMethods(classTesting.TestingClass);
                System.Data.DataTable dtMissTest_new = GetMissingUnitTestTable(sourceMethods, desMethods, classTesting.ClassName);

                DataView view = dtMissTest_new.DefaultView;
                view.Sort = "MissingUnitTests ASC";
                System.Data.DataTable sortedTable = view.ToTable();

                sortedTable.Rows.Add("", "");

                dtMissTest.Merge(sortedTable, false, MissingSchemaAction.Add);
            }


            DataSet ds = new DataSet();
            ds.Tables.Add(dtMissTest);
            ExportToExcel(ds);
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

        private System.Data.DataTable GetMissingUnitTestTable(MethodInfo[] sourceMethods, MethodInfo[] desMethods, string testClassName) {

            System.Data.DataTable DT = new System.Data.DataTable();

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
                    DT.Rows.Add(testClassName, tag, srcMethods.Name);
                }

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


    }
}
