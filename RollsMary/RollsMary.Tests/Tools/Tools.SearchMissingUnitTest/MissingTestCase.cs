//**************************************************************************************
// Model update at 2021/03/09 16:45
//**************************************************************************************
using System;
using System.Collections.Generic;
using System.Data;
using System.Reflection;
using System.Configuration;
using System.Data.SqlClient;
using Microsoft.Office.Interop.Excel;
using MissingUnitTestCases.Model;
// Rollsmary
using RollsMary.Data.Infos.Accounting;
using RollsMary.Data.Infos.Accounting.Tests;
using RollsMary.Data.Infos.Agent;
using Rx_Data_Agent = RollsMary.Data.Infos.Agent;
using Rx_Data_AgentTests = RollsMary.Data.Infos.Agent.Tests;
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
using RollsMary.Data.Infos.OpWSDb;
using RollsMary.Data.Infos.OpWSDb.Tests;
using RollsMary.Data.Infos.Others;
using RollsMary.Data.Infos.Others.Tests;
using RollsMary.Data.Infos.Place;
using RollsMary.Data.Infos.Place.Tests;
using RollsMary.Data.Infos.Poker;
using RollsMary.Data.Infos.Poker.Tests;
using RollsMary.Data.Infos;     // ReportInfo
using RollsMary.Data.Infos.Report.Tests;
using RollsMary.Data.Infos.ReportOperateDb;
using RollsMary.Data.Infos.ReportOperateDb.Tests;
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
using RollsMary.Data.Infos.WebApi;
using RollsMary.Data.Infos.WebApi.Tests;
using RollsMary.Data.Infos.WebApiOperateDb;
using RollsMary.Data.Infos.WebApiOperateDb.Tests;
//CRM
using CRM_Data_Agent = CRM.Data.Infos.Agent;
using CRM_Data_AgentTests = CRM.Data.Infos.Agent.Tests;
using CRM.Data.Infos.Booking;
using CRM.Data.Infos.Booking.Tests;
using CRM.Data.Infos.IM;
using CRM.Data.Infos.IM.Tests;
using CRM.Data.Infos.Inventory;
using CRM.Data.Infos.Inventory.Tests;
using CRM_Data_Marketing = CRM.Data.Infos.Marketing;
using CRM_Data_MarketingTests = CRM.Data.Infos.Marketing.Tests;
using CRM_Data_Master = CRM.Data.Infos.Master;
using CRM_Data_MasterTests = CRM.Data.Infos.Master.Tests;
using CRM.Data.Infos.Other;
using CRM.Data.Infos.Other.Tests;
using CRM_Data_Report = CRM.Data.Infos.Report;
using CRM_Data_ReportTests = CRM.DataTests.Infos.Report;
using CRM.Data.Infos.Share;
using CRM.Data.Infos.Share.Tests;
//using CRM.DataTests.Features;
// WebApi
using WebApi_BnuInfo = RollsMary.WebAPI.BNU.Controllers;
using WebApi_BnuInfoTests = RollsMary.WebAPI.BNU.Info.Tests;
using WebApi_BtmInfo = RollsMary.WebAPI.BTM.Controllers;
using WebApi_BtmInfoTests = RollsMary.WebAPI.BTM.Info.Tests;
using WebApi_CerInfo = RollsMary.WebAPI.CER.Controllers;
using WebApi_CerInfoTests = RollsMary.WebAPI.CER.Info.Tests;
using WebApi_CiscoInfo = RollsMary.WebAPI.CISCO.Controllers;
using WebApi_CiscoInfoTests = RollsMary.WebAPI.CISCO.Info.Tests;
using WebApi_CrmInfo = RollsMary.WebAPI.CRM.Controllers;
using WebApi_CrmInfoTests = RollsMary.WebAPI.CRM.Info.Tests;
using WebApi_CrmDbInfo = RollsMary.WebAPI.CRMDB.Controllers;
using WebApi_CrmDbInfoTests = RollsMary.WebAPI.CRMDB.Info.Tests;
using WebApi_EmiInfo = RollsMary.WebAPI.EMI.Controllers;
using WebApi_EmiInfoTests = RollsMary.WebAPI.EMI.Info.Tests;
using WebApi_LimoInfo = RollsMary.WebAPI.LIMO.Controllers;
using WebApi_LimoInfoTests = RollsMary.WebAPI.LIMO.Info.Tests;
using WebApi_LyncsonInfo = Rollsmary.WebAPI.Lyncson.Controllers;
using WebApi_LyncsonInfoTests = RollsMary.WebAPI.Lyncson.Info.Tests;
//using WebApi_OpInfo = RollsMary.WebAPI.OP;
//using WebApi_OpInfoTests = RollsMary.WebAPI.OP.Info.Tests;
using WebApi_OpApiInfo = RollsMary.WebAPI.OpAPI.Controllers;
using WebApi_OpApiInfoTests = RollsMary.WebAPI.OPAPI.Info.Tests;
//using WebApi_OpDbInfo = RollsMary.WebAPI.OPDB;
//using WebApi_OpDbInfoTests = RollsMary.WebAPI.OPDB.Info.Tests;
using WebApi_PokerInfo = RollsMary.WebAPI.POKER.Info;
using WebApi_PokerInfoTests = RollsMary.WebAPI.POKER.Info.Tests;
//using WebApi_RoliPadInfo = RollsMary.WebAPI.RoliPad.Controllers;
//using WebApi_RoliPadInfoTests = RollsMary.WebAPI.RoliPad.Info.Tests;
using WebApi_RouteInfo = Rollsmary.WebAPI.Route.Controllers;
using WebApi_RouteInfoTests = RollsMary.WebAPI.Route.Info.Tests;
using WebApi_ScInfo = RollsMary.WebAPI.SC.Controllers;
using WebApi_ScInfoTests = RollsMary.WebAPI.SC.Info.Tests;
using WebApi_ScmInfo = RollsMary.WebAPI.SCM;
using WebApi_ScmInfoTests = RollsMary.WebAPI.SCM.Info.Tests;
using WebApi_SunInfo = RollsMary.WebAPI.SUN.Controllers;
using WebApi_SunInfoTests = RollsMary.WebAPI.SUN.Info.Tests;
using WebApi_SunKitchenInfo = RollsMary.WebAPI.SUNKitchen.Controllers;
using WebApi_SunKitchenInfoTests = RollsMary.WebAPI.SUNKitchen.Info.Tests;
using WebApi_TgInfo = RollsMary.WebAPI.TG.Controllers;
using WebApi_TgInfoTests = RollsMary.WebAPI.TG.Info.Tests;
using WebApi_UoInfo = RollsMary.WebAPI.UO.Controllers;
using WebApi_UoInfoTests = RollsMary.WebAPI.UO.Info.Tests;
using WebApi_YealinkInfo = RollsMary.WebAPI.YEALINK.Controllers;
using WebApi_YealinkInfoTests = RollsMary.WebAPI.YEALINK.Info.Tests;
using WebApi_UeInfo = RollsMary.WebAPI.UE.Controllers;
using WebApi_UeInfoTests = RollsMary.WebAPI.UE.Info.Tests;
using WebApi_SMSInfo = RollsMary.WebAPI.SMS.Controllers;
using WebApi_SMSInfoTests = RollsMary.WebAPI.SMS.Info.Tests;

/* script to count ut test case
    SELECT * 
    FROM rollsmary.IntegrationTest_Rm ut
    INNER JOIN rollsmary.IntegrationTest_Rm_Data utd ON utd.TestRID =  ut.RowID
    WHERE ut.RecStatus='A' AND utd.Environment IN ('common','uat')
	    AND ut.Module NOT LIKE N'%webapi[\_]%' 
	    AND ut.Module IN ('accounting','agent','base','bplay','Core','CreditControl','EMI', 'Enquiry','expense', 'foreign','IVR','marker','Marketing','master','OpCentral','Operate','OperateDb','OpWsDb','Others','Place','Poker','Report','ReportOperateDb','Rolling','Settlement','SMS','SMSOperateDb','Store'
						    ,'UpdateClient','VIP','WebApi','WebApiOperateDb')

    SELECT * 
    FROM rollsmary.IntegrationTest_Rm ut
    INNER JOIN rollsmary.IntegrationTest_Rm_Data utd ON utd.TestRID =  ut.RowID
    WHERE ut.RecStatus='A' AND utd.Environment IN ('common','uat')
	    AND ut.Module LIKE N'%webapi[\_]%' 
	    AND ut.Module IN ('WebAPI_BNU','WebAPI_BTM','WebAPI_CER','WebAPI_CISCO','WebAPI_CRM','WebAPI_CRMDB','WebAPI_EMI','WebAPI_LIMO','WebAPI_Lyncson','WebAPI_OPAPI','WebAPI_POKER','WebAPI_Route','WebAPI_SC','WebAPI_SUN_AccountApp','WebAPI_SUN_AgentApp'
						    ,'WebAPI_SUN_AGENT','WebAPI_SUN_AGENTMD','WebAPI_SUN_CREDITAPP','WebAPI_SUN_CreditControl','WebAPI_SUN_NonStdLossNotice','WebAPI_SUN_PenaltyApp','WebAPI_SUN_PointApp','WebAPI_SUN_ReturnCommApp','WebAPI_SUN_ShareApp','WebAPI_SUN_SpecificCommApp','WebAPI_SUN'
						    ,'WebAPI_SUN_CRM','WebAPI_SUN_HR','WebAPI_SUN_MD','WebAPI_SUN_MDKPI','WebAPI_SUN_TRIP','WebAPI_SUN_VIP','WebAPI_SUN_MD_V2','WebAPI_SUN_V2','WebAPI_SUN_MD_V3','WebAPI_SUNKitchen','WebAPI_TG_SunTrip','WebAPI_TG','WebAPI_UO','WebAPI_YEALINK')	

    SELECT * 
    FROM crm.IntegrationTest_Crm ut
    INNER JOIN crm.IntegrationTest_Crm_Data utd ON utd.TestRID =  ut.RowID
    WHERE ut.RecStatus='A' AND utd.Environment IN ('common','uat')
	    AND ut.Module IN ('agent','Booking','im','Inventory','Marketing','Master','Other','Report','Share')
*/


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
            List<CompareModel> lstClasses = new List<CompareModel>();
            CompareModel cls_Test = new CompareModel();

            //--------------------------------------------------------------------------------
            // Rollsmary.Data
            //--------------------------------------------------------------------------------
            CompareModel cls_AccountingInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() };
            cls_AccountingInfo.Project = "RollsMary";
            cls_AccountingInfo.ClassName = "AccountingInfo";
            cls_AccountingInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(AccountingInfo) });
            cls_AccountingInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(AccountingInfoTests) });
            lstClasses.Add(cls_AccountingInfo);

            CompareModel cls_AgentInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_AgentInfo.Project = "RollsMary";
            cls_AgentInfo.ClassName = "AgentInfo";
            cls_AgentInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(Rx_Data_Agent.AgentInfo) });
            cls_AgentInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(Rx_Data_AgentTests.AgentInfoTests) });
            lstClasses.Add(cls_AgentInfo);

            CompareModel clsBaseInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsBaseInfo.Project = "RollsMary";
            clsBaseInfo.ClassName = "BaseInfo";
            clsBaseInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(BaseInfo) });
            clsBaseInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(BaseInfoTests) });
            lstClasses.Add(clsBaseInfo);

            CompareModel cls_BPlayInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_BPlayInfo.Project = "RollsMary";
            cls_BPlayInfo.ClassName = "BPlayInfo";
            cls_BPlayInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(BPlayInfo) });
            cls_BPlayInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(BPlayInfoTests) });
            lstClasses.Add(cls_BPlayInfo);

            CompareModel clsCoreInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsCoreInfo.Project = "RollsMary";
            clsCoreInfo.ClassName = "CoreInfo";
            clsCoreInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(CoreInfo) });
            clsCoreInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(CoreInfoTests) });
            lstClasses.Add(clsCoreInfo);

            CompareModel clsCreditControlInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsCreditControlInfo.Project = "RollsMary";
            clsCreditControlInfo.ClassName = "CreditControlInfo";
            clsCreditControlInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(CreditControlInfo) });
            clsCreditControlInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(CreditControlInfoTests) });
            lstClasses.Add(clsCreditControlInfo);

            CompareModel clsEMIInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsEMIInfo.Project = "RollsMary";
            clsEMIInfo.ClassName = "EMIInfo";
            clsEMIInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(EMIInfo) });
            clsEMIInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(EMIInfoTests) });
            lstClasses.Add(clsEMIInfo);

            CompareModel clsEnquiryInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsEnquiryInfo.Project = "RollsMary";
            clsEnquiryInfo.ClassName = "EnquiryInfo";
            clsEnquiryInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(EnquiryInfo) });
            clsEnquiryInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(EnquiryInfoTests) });
            lstClasses.Add(clsEnquiryInfo);

            CompareModel clsExpenseInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsExpenseInfo.Project = "RollsMary";
            clsExpenseInfo.ClassName = "ExpenseInfo";
            clsExpenseInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(ExpenseInfo) });
            clsExpenseInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(ExpenseInfoTests) });
            lstClasses.Add(clsExpenseInfo);

            CompareModel clsForeignInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsForeignInfo.Project = "RollsMary";
            clsForeignInfo.ClassName = "ForeignInfo";
            clsForeignInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(ForeignInfo) });
            clsForeignInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(ForeignInfoTests) });
            lstClasses.Add(clsForeignInfo);

            CompareModel clsIVRInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsIVRInfo.Project = "RollsMary";
            clsIVRInfo.ClassName = "IVRInfo";
            clsIVRInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(IVRInfo) });
            clsIVRInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(IVRInfoTests) });
            lstClasses.Add(clsIVRInfo);

            CompareModel clsMarkerInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsMarkerInfo.Project = "RollsMary";
            clsMarkerInfo.ClassName = "MarkerInfo";
            clsMarkerInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(MarkerInfo) });
            clsMarkerInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(MarkerInfoTests) });
            lstClasses.Add(clsMarkerInfo);

            CompareModel clsMarketingInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsMarketingInfo.Project = "RollsMary";
            clsMarketingInfo.ClassName = "MarketingInfo";
            clsMarketingInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(MarketingInfo) });
            clsMarketingInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(MarketingInfoTests) });
            lstClasses.Add(clsMarketingInfo);

            CompareModel clsMasterInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsMasterInfo.Project = "RollsMary";
            clsMasterInfo.ClassName = "MasterInfo";
            clsMasterInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(MasterInfo) });
            clsMasterInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(MasterInfoTests) });
            lstClasses.Add(clsMasterInfo);

            CompareModel clsOpCentralInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsOpCentralInfo.Project = "RollsMary";
            clsOpCentralInfo.ClassName = "OpCentralInfo";
            clsOpCentralInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(OpCentralInfo) });
            clsOpCentralInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(OpCentralInfoTests) });
            lstClasses.Add(clsOpCentralInfo);

            CompareModel clsOperateInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsOperateInfo.Project = "RollsMary";
            clsOperateInfo.ClassName = "OperateInfo";
            clsOperateInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(OperateInfo) });
            clsOperateInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(OperateInfoTests) });
            lstClasses.Add(clsOperateInfo);

            CompareModel clsOperateDbInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsOperateDbInfo.Project = "RollsMary";
            clsOperateDbInfo.ClassName = "OperateDbInfo";
            clsOperateDbInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(OperateDbInfo) });
            clsOperateDbInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(OperateDbInfoTests) });
            lstClasses.Add(clsOperateDbInfo);

            /* OperateSMSDb No File
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() };;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "OperateSMSDbInfo";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(OperateSMSDbInfo) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(OperateSMSDbInfoTests) });
            lstClasses.Add(cls_Test);
            */

            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "OpWsDbInfo";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(OpWSDbInfo) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(OpWSDbInfoTests) });
            lstClasses.Add(cls_Test);

            CompareModel clsOthersInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsOthersInfo.Project = "RollsMary";
            clsOthersInfo.ClassName = "OthersInfo";
            clsOthersInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(OthersInfo) });
            clsOthersInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(OthersInfoTests) });
            lstClasses.Add(clsOthersInfo);

            CompareModel clsPlaceInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsPlaceInfo.Project = "RollsMary";
            clsPlaceInfo.ClassName = "PlaceInfo";
            clsPlaceInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(PlaceInfo) });
            clsPlaceInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(PlaceInfoTests) });
            lstClasses.Add(clsPlaceInfo);

            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "PokerInfo";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(PokerInfo) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(PokerInfoTests) });
            lstClasses.Add(cls_Test);

            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "ReportInfo";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(ReportInfo) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(ReportInfoTests) });
            lstClasses.Add(cls_Test);

            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "ReportOperateDbInfo";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(ReportOperateDbInfo) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(ReportOperateDbInfoTests) });
            lstClasses.Add(cls_Test);

            CompareModel clsRollingInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsRollingInfo.Project = "RollsMary";
            clsRollingInfo.ClassName = "RollingInfo";
            clsRollingInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(RollingInfo) });
            clsRollingInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(RollingInfoTests) });
            lstClasses.Add(clsRollingInfo);

            CompareModel clsSettlementInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsSettlementInfo.Project = "RollsMary";
            clsSettlementInfo.ClassName = "SettlementInfo";
            clsSettlementInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(SettlementInfo) });
            clsSettlementInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(SettlementInfoTests) });
            lstClasses.Add(clsSettlementInfo);

            CompareModel clsSMSInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsSMSInfo.Project = "RollsMary";
            clsSMSInfo.ClassName = "SMSInfo";
            clsSMSInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(SMSInfo) });
            clsSMSInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(SMSInfoTests) });
            lstClasses.Add(clsSMSInfo);

            CompareModel clsSMSOperateDbInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsSMSOperateDbInfo.Project = "RollsMary";
            clsSMSOperateDbInfo.ClassName = "SMSOperateDbInfo";
            clsSMSOperateDbInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(SMSOperateDbInfo) });
            clsSMSOperateDbInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(SMSOperateDbInfoTests) });
            lstClasses.Add(clsSMSOperateDbInfo);

            CompareModel clsStoreInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsStoreInfo.Project = "RollsMary";
            clsStoreInfo.ClassName = "StoreInfo";
            clsStoreInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(StoreInfo) });
            clsStoreInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(StoreInfoTests) });
            lstClasses.Add(clsStoreInfo);

            /* remove telebet test, telebet move to UE Project
            CompareModel clsTelebetInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsTelebetInfo.Project = "RollsMary";
            clsTelebetInfo.ClassName = "TelebetInfo";
            clsTelebetInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(TelebetInfo) });
            clsTelebetInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(TelebetInfoTests) });
            lstClasses.Add(clsTelebetInfo);
            */

            CompareModel clsUpdateClientInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsUpdateClientInfo.Project = "RollsMary";
            clsUpdateClientInfo.ClassName = "UpdateClientInfo";
            clsUpdateClientInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(UpdateClientInfo) });
            clsUpdateClientInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(UpdateClientInfoTests) });
            lstClasses.Add(clsUpdateClientInfo);

            CompareModel clsVIPInfo = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            clsVIPInfo.Project = "RollsMary";
            clsVIPInfo.ClassName = "VIPInfo";
            clsVIPInfo.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(VIPInfo) });
            clsVIPInfo.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(VIPInfoTests) });
            lstClasses.Add(clsVIPInfo);

            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebApiInfo";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApiInfo) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApiInfoTests) });
            lstClasses.Add(cls_Test);

            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebApiOperateDbInfo";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApiOperateDbInfo) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApiOperateDbInfoTests) });
            lstClasses.Add(cls_Test);

            //--------------------------------------------------------------------------------
            // CRM.Data
            //--------------------------------------------------------------------------------
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "CRM";
            cls_Test.ClassName = "AgentInfo";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(CRM_Data_Agent.AgentInfo) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(CRM_Data_AgentTests.AgentInfoTests) });
            lstClasses.Add(cls_Test);

            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "CRM";
            cls_Test.ClassName = "BookingInfo";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(BookingInfo) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(BookingInfoTests) });
            lstClasses.Add(cls_Test);

            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "CRM";
            cls_Test.ClassName = "IMInfo";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(IMInfo) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(IMInfoTests) });
            lstClasses.Add(cls_Test);

            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "CRM";
            cls_Test.ClassName = "InventoryInfo";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(InventoryInfo) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(InventoryInfoTests) });
            lstClasses.Add(cls_Test);

            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "CRM";
            cls_Test.ClassName = "MarketingInfo";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(CRM_Data_Marketing.MarketingInfo) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(CRM_Data_MarketingTests.MarketingInfoTests) });
            lstClasses.Add(cls_Test);

            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "CRM";
            cls_Test.ClassName = "MasterInfo";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(CRM_Data_Master.MasterInfo) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(CRM_Data_MasterTests.MasterInfoTests) });
            lstClasses.Add(cls_Test);

            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "CRM";
            cls_Test.ClassName = "OtherInfo";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(OtherInfo) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(OtherInfoTests) });
            lstClasses.Add(cls_Test);

            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "CRM";
            cls_Test.ClassName = "ReportInfo";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(CRM_Data_Report.ReportInfo), IsExclude_ByteRtnType = true });
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(CRM_Data_Report.ExcelReport.ExcelReportInfo), IsExclude_ByteRtnType = true });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(CRM_Data_ReportTests.ReportInfoTest) });
            lstClasses.Add(cls_Test);

            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "CRM";
            cls_Test.ClassName = "ShareInfo";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(ShareInfo) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(ShareInfoTests) });
            lstClasses.Add(cls_Test);

            //--------------------------------------------------------------------------------
            // WebApi
            //
            // **** Remark:
            // WebApi - (Use postman to Test, the file move to SunErp Project - test_e2e folder)
            // eg.ollsMary.WebAPI.Finance
            //--------------------------------------------------------------------------------

            // BNU (V1)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_BNU";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_BnuInfo.V1.BNUController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_BnuInfoTests.BNUv1Tests) });
            lstClasses.Add(cls_Test);

            // BTM (V1)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_BTM";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_BtmInfo.V1.ApiBTMController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_BtmInfoTests.BTMv1Tests) });
            lstClasses.Add(cls_Test);

            // CER (V1)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_CER";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_CerInfo.V1.CERController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_CerInfoTests.CERv1Tests) });
            lstClasses.Add(cls_Test);

            // CISCO (V1)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_CISCO";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_CiscoInfo.V1.MainController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_CiscoInfoTests.CISCOv1Tests) });
            lstClasses.Add(cls_Test);

            // CRM (V1)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_CRM";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_CrmInfo.V1.ApiCRMController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_CrmInfoTests.CRMv1Tests) });
            lstClasses.Add(cls_Test);

            // CRM (V2)
            /* WebAPI_CRM_V2 (no test)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_CRM_V2";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_CrmInfo.V2.ApiCRMController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_CrmInfoTests.CRMv1Tests) });
            lstClasses.Add(cls_Test);
            */

            // CRMDB (V1)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_CRMDB";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_CrmDbInfo.V1.ApiCRMDBController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_CrmDbInfoTests.CRMDBv1Tests) });
            lstClasses.Add(cls_Test);

            // EMI (V1)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_EMI";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_EmiInfo.V1.ApiEMIController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_EmiInfoTests.EMIv1Tests) });
            lstClasses.Add(cls_Test);

            // Finance
            /* RollsMary.WebAPI.Finace
              Test at Postman (SunErp - e2e Test)
            */

            // LIMO (V1)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_LIMO";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_LimoInfo.V1.ApiLIMOController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_LimoInfoTests.LIMOv1Tests) });
            lstClasses.Add(cls_Test);

            // Lyncson (V1)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_Lyncson";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_LyncsonInfo.V1.LyncsonReportController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_LyncsonInfoTests.Lyncsonv1Tests) });
            lstClasses.Add(cls_Test);

            // OP
            /*  Test at Rollsmary.Data.Tests.WebAPI.WebApiInfo
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_OP";
            */

            // OPAPI (V1)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_OPAPI";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_OpApiInfo.V1.ApiOpAPIController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_OpApiInfoTests.OPAPIv1Tests) });
            lstClasses.Add(cls_Test);

            // OPAPIPage 
            /* (no need to test) */

            // OpCentralBid (no need to test)
            /* (no need to test) */

            // OPDB
            /*  Test at Rollsmary.Data.Tests.WebApiOperateDb.WebApiOperateDbInfo
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_OPDB";
            */

            // OpWS (no need to test)
            /* (no need to test) */

            // POKER (V1)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_POKER";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_PokerInfo.DataAccessObject) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_PokerInfoTests.POKERv1Tests) });
            lstClasses.Add(cls_Test);

            // RoliPad (V1)
            /* WebAPI_RoliPad (no use)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_RoliPad";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_RoliPadInfo.V1.ApiIPADController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_RoliPadInfoTests.RoliPadv1Tests) });
            lstClasses.Add(cls_Test);
            */

            // Route (V1)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_Route";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_RouteInfo.V1.ApiRouteController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_RouteInfoTests.Routev1Tests) });
            lstClasses.Add(cls_Test);

            // SC (V1)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SC";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_ScInfo.V1.ApiSCController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_ScInfoTests.SCv1Tests) });
            lstClasses.Add(cls_Test);

            // SC (V2)
            /* WebAPI_SC_V2 (no use)
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SC_V2";            
            */

            // SCM (V2)
            /* WebAPI_SCM_V2 (no use)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SCM_V2";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_ScmInfo.Controllers.V2.SCMController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_ScmInfoTests.SCMv2Tests) });
            lstClasses.Add(cls_Test);
            */

            // SCM (V3)
            /* WebAPI_SCM_V3 (no use)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SCM_V3";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_ScmInfo.Info.DataAccessObject) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_ScmInfoTests.SCMv3Tests) });
            lstClasses.Add(cls_Test);
            */

            // SMS (V1)
            /* no need to test
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SMS";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SMSInfo.V1.ApiSMSController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SMSInfoTests.SMSTests) });
            lstClasses.Add(cls_Test);
            */

            // SUN (V1) - AccountApp
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_AccountApp";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiAccountApplicationController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.AccountAppv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - AgentApp
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_AgentApp";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiAgentApplicationController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.AgentAppv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - Agent
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_AGENT";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiAgentController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.Agentv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - AgentMD
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_AGENTMD";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiAgentMDController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.AgentMDv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - CreditApp
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_CREDITAPP";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiCreditApplicationController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.CreditAppv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - CreditControl
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_CreditControl";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiCreditControlController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.CreditControlv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - General
            /* no use             
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_GENERAL";            
            */

            // SUN (V1) - NonStandardLossNotice
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_NonStdLossNotice";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiNonStandardLossNoticeController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.NonStandardLossNoticev1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - PenaltyApp
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_PenaltyApp";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiPenaltyApplicationController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.PenaltyAppv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - PointApp
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_PointApp";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiPointApplicationController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.PointAppv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - ReturnedCommissionApp
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_ReturnCommApp";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiReturnedCommissionApplicationController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.ReturnedCommAppv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - ShareApp
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_ShareApp";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiShareApplicationController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.ShareAppv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - SpecificCommissionApp
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_SpecificCommApp";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiSpecificCommissionApplicationController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.SpecificCommAppv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - SUN, SUNBASE
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiSUNController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.SUNv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - SUNCRM
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_CRM";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiSUNCRMController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.SUNCRMv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - SUNHR
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_HR";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiSUNHRController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.SUNHRv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - SUNMD
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_MD";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiSUNMDController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.SUNMDv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - SUNMDKPI
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_MDKPI";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiSUNMDKPIController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.SUNMDKPIv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - SUNTrip
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_TRIP";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiSUNTripController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.SUNTripv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V1) - SUNVIP
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_VIP";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V1.ApiSUNVIPController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.SUNVIPv1Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V2) - SUNMD
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_MD_V2";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V2.ApiSUNMDController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.SUNMDv2Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V2) - SUN
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_V2";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V2.ApiSUNv2Controller) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.SUNv2Tests) });
            lstClasses.Add(cls_Test);

            // SUN (V3) - SUNMD
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUN_MD_V3";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfo.V3.ApiSUNMDController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunInfoTests.SUNMDv3Tests) });
            lstClasses.Add(cls_Test);

            // SUNKitchen (V1)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_SUNKitchen";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunKitchenInfo.V1.ApiSunKitchenController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_SunKitchenInfoTests.SUNKitchenv1Tests) });
            lstClasses.Add(cls_Test);

            // TG (V1) - SunTrip
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_TG_SunTrip";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_TgInfo.V1.ApiSunTripController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_TgInfoTests.SunTripv1Tests) });
            lstClasses.Add(cls_Test);

            // TG (V1) - TG
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_TG";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_TgInfo.V1.ApiTGController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_TgInfoTests.TGv1Tests) });
            lstClasses.Add(cls_Test);

            // UE (V1)
            /* no use
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_UE";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_UeInfo.V1.ApiUEController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_UeInfoTests.UEv1Tests) });
            lstClasses.Add(cls_Test);
            */

            // UO (V1)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_UO";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_UoInfo.V1.ApiUOController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_UoInfoTests.UOv1Tests) });
            lstClasses.Add(cls_Test);

            // UO (V2)
            /* no use             
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_UO_V2";            
            */

            // YEALINK (V1)
            cls_Test = new CompareModel() { SourceClass = new List<CompareDtlModel>(), TestingClass = new List<CompareDtlModel>() }; ;
            cls_Test.Project = "RollsMary";
            cls_Test.ClassName = "WebAPI_YEALINK";
            cls_Test.SourceClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_YealinkInfo.V1.MainController) });
            cls_Test.TestingClass.Add(new CompareDtlModel() { ClassInfo = typeof(WebApi_YealinkInfoTests.YEALINKv1Tests) });
            lstClasses.Add(cls_Test);

            //--------------------------------------------------------------------------
            System.Data.DataTable dtMissTest = new System.Data.DataTable();
            List<MethodDtl> sourceMethods = null;
            List<MethodDtl> desMethods;
            string getUnitTestProject = ""; // marco use to get unit test method list
            string getUnitTestMethodList = ""; // marco use to get unit test method list
            //string getUnitTestProject = "CRM"; // marco use to get unit test method list
            //string getUnitTestMethodList = "Marketing" + "Info"; // marco use to get unit test method list
            foreach (CompareModel classTesting in lstClasses) {
                if (getUnitTestMethodList != "" && classTesting.Project.ToString() + '_' + classTesting.ClassName.ToString() != getUnitTestProject + '_' + getUnitTestMethodList) {
                    continue;
                }

                sourceMethods = GetMethods(classTesting.SourceClass);
                desMethods = GetMethods(classTesting.TestingClass);
                System.Data.DataTable dtMissTest_new = new System.Data.DataTable();
                DataView view = null;

                if (getUnitTestMethodList == "") {
                    // to DB
                    dtMissTest_new = GetMissingUnitTestTable(sourceMethods, desMethods, classTesting.Project, classTesting.ClassName);
                    view = dtMissTest_new.DefaultView;
                    view.Sort = "MissingUnitTests ASC";
                } else {
                    // to Excel
                    dtMissTest_new = GetUnitTestList(desMethods, classTesting.Project, classTesting.ClassName);
                    view = dtMissTest_new.DefaultView;
                }

                System.Data.DataTable sortedTable = view.ToTable();

                sortedTable.Rows.Add("", "");

                dtMissTest.Merge(sortedTable, false, MissingSchemaAction.Add);

            }

            DataSet ds = new DataSet();
            ds.Tables.Add(dtMissTest);
            if (getUnitTestMethodList == "") {
                InsertToDb(ds);
            } else {
                ExportToExcel(ds);
            }
        }

        private List<MethodDtl> GetMethods(List<CompareDtlModel> ClassInfoList) {
            MethodInfo[] methodInfos = null;
            List<MethodDtl> methodDtlList = new List<MethodDtl>();
            foreach (CompareDtlModel classDtl in ClassInfoList) {
                //Type myType = (typeof(BaseInfo));                
                methodInfos = classDtl.ClassInfo.GetMethods(BindingFlags.Public | BindingFlags.Instance);

                for (int i = 0; i < methodInfos.Length; i++) {
                    if (classDtl.IsExclude_ByteRtnType == true) {
                        if (methodInfos[i].ReturnType.Name.ToUpper() != "BYTE[]") {
                            methodDtlList.Add(new MethodDtl() { ClassName = methodInfos[i].DeclaringType.Name, MethodName = methodInfos[i].Name.ToString() });
                        }
                    } else {
                        methodDtlList.Add(new MethodDtl() { ClassName = methodInfos[i].DeclaringType.Name, MethodName = methodInfos[i].Name.ToString() });
                    }
                }
            }
            return methodDtlList;
        }

        private System.Data.DataTable GetMissingUnitTestTable(List<MethodDtl> sourceMethods, List<MethodDtl> desMethods, string testProject, string testClassName) {

            System.Data.DataTable DT = new System.Data.DataTable();
            MethodDtl itemfind;

            DT.Columns.Add("ProjectName");
            DT.Columns.Add("ClassNames");
            DT.Columns.Add("Tag");
            DT.Columns.Add("MissingUnitTests");
            string tag = "";

            foreach (MethodDtl methoditem in sourceMethods) {
                string srcMethodsName = methoditem.MethodName;
                if (srcMethodsName.Contains("set_") || srcMethodsName.Contains("get_") || srcMethodsName == "Dispose" || srcMethodsName == "ExecuteAsync" || srcMethodsName == "Validate") {
                    continue;
                }
                itemfind = desMethods.Find(q => q.MethodName.Substring(0, (q.MethodName.LastIndexOf("Test")) >= 0 ? (q.MethodName.LastIndexOf("Test")) : q.MethodName.Length) == srcMethodsName);
                if (itemfind == null) {
                    if (srcMethodsName.Contains("Get")) {
                        tag = "Get";
                    } else if (srcMethodsName.Contains("Set")) {
                        tag = "Set";
                    } else {
                        tag = "Other";
                    }
                    DT.Rows.Add(testProject, testClassName, tag, srcMethodsName);
                }
            }

            // find ut source list
            //foreach (MethodDtl methoditem in desMethods) {
            //    string srcMethodsName = methoditem.MethodName.Substring(0, (methoditem.MethodName.LastIndexOf("Test")) >= 0 ? (methoditem.MethodName.LastIndexOf("Test")) : methoditem.MethodName.Length);
            //    DT.Rows.Add(testProject, testClassName, tag, srcMethodsName);
            //}

            return DT;

        }

        private System.Data.DataTable GetUnitTestList(List<MethodDtl> desMethods, string testProject, string testClassName) {
            // marco use to get unit test method list
            System.Data.DataTable DT = new System.Data.DataTable();

            DT.Columns.Add("ProjectName");
            DT.Columns.Add("Tag");
            DT.Columns.Add("ClassNames");
            DT.Columns.Add("MissingUnitTests");
            DT.Columns.Add("EXEC");
            string tag = "";
            foreach (MethodDtl methoditem in desMethods) {
                string srcMethodsName = methoditem.MethodName;
                if (srcMethodsName.Contains("Get")) {
                    tag = "Get";
                } else if (srcMethodsName.Contains("Set")) {
                    tag = "Set";
                } else {
                    tag = "Other";
                }
                DT.Rows.Add(testClassName, tag, srcMethodsName.Replace("Test", ""),
                    "EXEC [qaSpa].[IntegrationTest_AddCheckStructure] 'Rollsmary', '', '" + srcMethodsName.Replace("Test", "") + "', '', '" + testClassName.Replace("Info", "") + "', 'RPT', 'N', 'Y'"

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
            SqlCommand _sqlCmd = new SqlCommand("qaSpa.IntegrationTest_AddSearchMissing", _sqlConn);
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
