using CRM.Data.DataContext.AgentDataContext;
using CRM.Data.Helpers;
using CRM.Data.Infos.Agent;
using CRM.Data.RequestModels.Agent;
using NUnit.Framework;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;
using TechTalk.SpecFlow;

namespace CRM.DataTests.StepDefinitions {
    [Binding]
    public class ActionAccountRelationshipsAnalysisSteps {
        private AgentInfo __info = null;
        private string __agentCodeIn;
        private GetAccountAnalysisAgentInfoResult __accountAnalysisAgentInfoData;
        private GetDownlineSettingsResult __defaultValueForDownliner;
        private GetDownlineSettingsResult __defaultValueFromUpliners;
        private GetAccountAnalysisResult __accountAnalysisData;
        private string __downlineSettingsType;

        [Given(@"AgentInfo setup db instance")]
        public void GivenAgentInfoSetupDbInstance() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");

            if (__info == null)
                __info = new AgentInfo();


            LoginInfo.wCompMainNo = 10;
            LoginInfo.wUserRid = 10000000010001;
        }

        [Given(@"load AccountRelationshipsAnalysis List")]
        public void GivenLoadAccountRelationshipsAnalysisList() {
            var _rt = new GetAccountRelationshipAnalysisLstRt() {
                pAgentCodeIn = "1000010181",
                pAgentLevel = 0,
                bPageSize = 20,
                bPageNum = 1
            };
            string _msg = "";
            var _list = __info.GetAccountRelationshipAnalysisLst(_rt, ref _msg);
            //Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg), "GetAccountRelationshipAnalysisLst：load error: " + _msg);
            Assert.IsTrue(_list != null && _list.Count > 0, "GetAccountRelationshipAnalysisLst: no data loaded");
            __agentCodeIn = _list.Select(x => x.wAgentCodeIn).FirstOrDefault();
        }

        [When(@"I save ActionAccountRelationshipsAnalysis")]
        public void WhenISaveActionAccountRelationshipsAnalysis() {
            ActionAccountRelationshipsAnalysisRt rt = new ActionAccountRelationshipsAnalysisRt { bIp = LoginInfo.wCurrentIp };
            rt.pResult = new ActionAccountRelationshipsAnalysisSubResult();
            ActionType typeOfAction = ActionType.INSERT;
            SetAccountRelationshipDownlineSettingsResult setDownlineSettingsResult = new SetAccountRelationshipDownlineSettingsResult() {
                RowID = __defaultValueForDownliner.RowID,
                wIsMeetingReminder = __defaultValueForDownliner.wIsMeetingReminder, //DefaultValueForDownliner.wIsMeetingReminder,
                wIsEventReminder = __defaultValueForDownliner.wIsEventReminder,
                wIsGiftReminder = __defaultValueForDownliner.wIsGiftReminder,
                wGiftRemark = __defaultValueForDownliner.wGiftRemark,
                wIsInvitationReminder = __defaultValueForDownliner.wIsInvitationReminder,
                wIsBirthdayReminder = __defaultValueForDownliner.wIsBirthdayReminder,
                wIsProvideRepaymentStatus = __defaultValueForDownliner.wIsProvideRepaymentStatus,
                wBirthdayMealPresentArrangement = __defaultValueForDownliner.wBirthdayMealPresentArrangement,
                wTargetAchievedGift = __defaultValueForDownliner.wTargetAchievedGift,
                wEventInvitation = __defaultValueForDownliner.wEventInvitation,
                wWaytoRemind = __defaultValueForDownliner.wWaytoRemind,
                wWaytoRemindRemarks = __defaultValueForDownliner.wWaytoRemindRemarks,
                wIsResponsibleForExpenses = __defaultValueForDownliner.wIsResponsibleForExpenses,
                wUplineSettingsType = "DEF",
                wIsContactInBarrierLanRegion = "YES",
                wIsNotContactInWorld = "YES",
                wAgentCodeIn = __agentCodeIn,
                wDownlineAgentCodeIn = null,
                wCrtBy = (__defaultValueForDownliner.RowID > 0) ? __defaultValueForDownliner.wCrtBy : (long)LoginInfo.wUserRid,
                wCrtDt = (__defaultValueForDownliner.RowID > 0) ? __defaultValueForDownliner.wCrtDt : DateTime.Now,
                wUpdDt = DateTime.Now,
                wUpdBy = (long)LoginInfo.wUserRid
            };

            SetAccountRelationshipUplinerSettingsResult setUplinerSettingResult = new SetAccountRelationshipUplinerSettingsResult() {
                RowID = __defaultValueFromUpliners.RowID,
                wIsMeetingReminder = __defaultValueFromUpliners.wIsMeetingReminder ?? "",
                wIsEventReminder = __defaultValueFromUpliners.wIsEventReminder ?? "",
                wIsGiftReminder = __defaultValueFromUpliners.wIsGiftReminder ?? "",
                wGiftRemark = __defaultValueFromUpliners.wGiftRemark ?? "",
                wIsInvitationReminder = __defaultValueFromUpliners.wIsInvitationReminder ?? "",
                wIsBirthdayReminder = __defaultValueFromUpliners.wIsBirthdayReminder ?? "",
                wIsProvideRepaymentStatus = __defaultValueFromUpliners.wIsProvideRepaymentStatus ?? "",
                wBirthdayMealPresentArrangement = __defaultValueFromUpliners.wBirthdayMealPresentArrangement ?? "",
                wTargetAchievedGift = __defaultValueFromUpliners.wTargetAchievedGift ?? "",
                wEventInvitation = __defaultValueFromUpliners.wEventInvitation ?? "",
                wWaytoRemind = __defaultValueFromUpliners.wWaytoRemind ?? "",
                wWaytoRemindRemarks = __defaultValueFromUpliners.wWaytoRemindRemarks ?? "",
                wIsResponsibleForExpenses = __defaultValueFromUpliners.wIsResponsibleForExpenses ?? "",
                wUplineSettingsType = __downlineSettingsType ?? "",
                wAgentCodeIn = (__defaultValueFromUpliners.RowID > 0) ? __defaultValueFromUpliners.wAgentCodeIn : __agentCodeIn, // "4000025393",//"1000010182",// will get the upline agent from the list view data
                wDownlineAgentCodeIn = __agentCodeIn,
                wIsContactInBarrierLanRegion = "YES",
                wIsNotContactInWorld = "YES",
                wCrtBy = (__defaultValueFromUpliners.RowID > 0) ? __defaultValueFromUpliners.wCrtBy : (long)LoginInfo.wUserRid,
                wCrtDt = (__defaultValueFromUpliners.RowID > 0) ? __defaultValueFromUpliners.wCrtDt : DateTime.Now,
                wUpdDt = DateTime.Now,
                wUpdBy = (long)LoginInfo.wUserRid
            };

            SetAccountAnalysisResult setAccountAnalysisResult = new SetAccountAnalysisResult() {
                RowID = __accountAnalysisData.RowID,
                wListSameNameAccount = __accountAnalysisData.wListSameNameAccount ?? "",
                wRelationship = __accountAnalysisData.wRelationship ?? "",
                wUplineRelation = __accountAnalysisData.wUplineRelation ?? "",
                wOtherBettingType = __accountAnalysisData.wOtherBettingType ?? "",
                wOperation = __accountAnalysisData.wOperation ?? "",
                wBRolling = __accountAnalysisData.wBRolling ?? "",
                wCardGame = __accountAnalysisData.wCardGame ?? "",
                wTripRecord = __accountAnalysisData.wTripRecord ?? "",
                wReturnToMarketingDept = __accountAnalysisData.wReturnToMarketingDept ?? "",
                wWorkWithCash = __accountAnalysisData.wWorkWithCash ?? "",
                wEventsWithSpecialApproval = __accountAnalysisData.wEventsWithSpecialApproval ?? "",
                wOtherLineGroup = __accountAnalysisData.wOtherLineGroup ?? "",
                wRemarks = __accountAnalysisData.wRemarks ?? "",
                wAgentCodeIn = __agentCodeIn,
                wAccountStatus = __accountAnalysisData.wAccountStatus ?? "",
                wAccountSubStatus = __accountAnalysisData.wAccountSubStatus ?? "",
                wCrtBy = (__accountAnalysisData.RowID > 0) ? __accountAnalysisData.wCrtBy : (long)LoginInfo.wUserRid,
                wCrtDt = (__accountAnalysisData.RowID > 0) ? __accountAnalysisData.wCrtDt : DateTime.Now,
                wUpdDt = DateTime.Now,
                wUpdBy = (long)LoginInfo.wUserRid
            };

            rt.pResult.pSetAccountRelationshipDownlineSettingsResult = setDownlineSettingsResult;
            rt.pResult.pSetAccountRelationshipUplinerSettingsResult = setUplinerSettingResult;
            rt.pResult.pSetAccountAnalysisResult = setAccountAnalysisResult;
            rt.bActionType = (__defaultValueForDownliner.RowID > 0) ? ActionType.UPDATE.ToString().ToCharArray()[0] : ActionType.INSERT.ToString().ToCharArray()[0];
            typeOfAction = (__defaultValueForDownliner.RowID > 0) ? ActionType.UPDATE : ActionType.INSERT;
            string _msg = "";
            int? _errorCode = 0;
            __info.ActionAccountRelationshipsAnalysis(rt, typeOfAction, ref _errorCode, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg, _errorCode), "ActionAccountRelationshipsAnalysis error: " + _msg);
        }

        [Then(@"Pick a record to load and edit")]
        public void ThenPickARecordToLoadAndEdit() {
            GetAccountAnalysisAgentInfoRt _rt = new GetAccountAnalysisAgentInfoRt() {
                pwAgentCodeIn = __agentCodeIn,
                pwLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            string _msg = "";
            var _list = __info.GetAccountAnalysisAgentInfo(_rt, ref _msg);
            Assert.IsTrue(_list != null && _list.Count > 0, "GetAccountAnalysisAgentInfo: no data loaded");
            __accountAnalysisAgentInfoData = _list.FirstOrDefault();

            GetAccountAnalysisRt _rt2 = new GetAccountAnalysisRt() {
                pwAgentCodeIn = __agentCodeIn,
                pwLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _list2 = __info.GetAccountAnalysis(_rt2, ref _msg);
            Assert.IsTrue(_list2 != null && _list2.Count > 0, "GetAccountAnalysisAgentInfo: no data loaded");
            __accountAnalysisData = _list2.FirstOrDefault();

            LoadDefaultValueForDownliner();
            //var _downlineSettingsType = __defaultValueFromUpliners.wUplineSettingsType ?? "DEF";
            //string _downlineSettingsType = null;
            LoadDefaultValueFromUpliners();

            __downlineSettingsType = __defaultValueFromUpliners.wUplineSettingsType ?? "DEF";

            if (__downlineSettingsType == "CUS" || __downlineSettingsType == "DEF") {
                LoadDefaultValueFromUpliners();
            } else if (__downlineSettingsType == "NIL") {
                __defaultValueFromUpliners.wIsMeetingReminder = string.Empty;
                __defaultValueFromUpliners.wIsEventReminder = string.Empty;
                __defaultValueFromUpliners.wIsGiftReminder = string.Empty;
                __defaultValueFromUpliners.wGiftRemark = string.Empty;
                __defaultValueFromUpliners.wIsInvitationReminder = string.Empty;
                __defaultValueFromUpliners.wIsBirthdayReminder = string.Empty;
                __defaultValueFromUpliners.wIsProvideRepaymentStatus = string.Empty;
                __defaultValueFromUpliners.wBirthdayMealPresentArrangement = string.Empty;
                __defaultValueFromUpliners.wTargetAchievedGift = string.Empty;
                __defaultValueFromUpliners.wEventInvitation = string.Empty;
                __defaultValueFromUpliners.wWaytoRemind = string.Empty;
                __defaultValueFromUpliners.wWaytoRemindRemarks = string.Empty;
                __defaultValueFromUpliners.wIsResponsibleForExpenses = string.Empty;
            }
        }

        [Then(@"the result should be OK")]
        public void ThenTheResultShouldBeOK() {
            //ScenarioContext.Current.Pending();
        }


        private void LoadDefaultValueForDownliner() {
            GetDownlineSettingsRt _rt2 = new GetDownlineSettingsRt() {
                pAgentCodeIn = __agentCodeIn,
                pForDownline = 1,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            string _msg = "";
            var _list2 = __info.GetDownlineSettings(_rt2, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg), "GetDownlineSettings：load error: " + _msg);
            if (_list2 != null && _list2.Count > 0) {
                __defaultValueForDownliner = _list2.FirstOrDefault();
            } else {
                __defaultValueForDownliner = new GetDownlineSettingsResult();
                __defaultValueForDownliner.wIsMeetingReminder = string.Empty;
                __defaultValueForDownliner.wIsEventReminder = string.Empty;
                __defaultValueForDownliner.wIsGiftReminder = string.Empty;
                __defaultValueForDownliner.wIsInvitationReminder = string.Empty;
                __defaultValueForDownliner.wIsBirthdayReminder = string.Empty;
                __defaultValueForDownliner.wIsProvideRepaymentStatus = string.Empty;
                __defaultValueForDownliner.wBirthdayMealPresentArrangement = string.Empty;
                __defaultValueForDownliner.wTargetAchievedGift = string.Empty;
                __defaultValueForDownliner.wEventInvitation = string.Empty;
                __defaultValueForDownliner.wWaytoRemind = string.Empty;
                __defaultValueForDownliner.wIsResponsibleForExpenses = string.Empty;
                __defaultValueForDownliner.wGiftRemark = string.Empty;
                __defaultValueForDownliner.wWaytoRemindRemarks = string.Empty;
            }
        }

        private void LoadDefaultValueFromUpliners() {
            GetDownlineSettingsRt _rt3 = new GetDownlineSettingsRt() {
                pAgentCodeIn = __agentCodeIn,
                pForDownline = 0,
                pUplineSettingType = __downlineSettingsType,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            string _msg = "";
            var _list3 = __info.GetDownlineSettings(_rt3, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg), "GetDownlineSettings upline：load error: " + _msg);
            if (_list3 != null && _list3.Count > 0) {
                __defaultValueFromUpliners = _list3.FirstOrDefault();
            } else {
                var RowId = (__defaultValueFromUpliners != null) ? __defaultValueFromUpliners.RowID : 0;

                __defaultValueFromUpliners = new GetDownlineSettingsResult();
                if (__downlineSettingsType == "DEF") {
                    __defaultValueForDownliner.RowID = RowId;
                }
                __defaultValueFromUpliners.wIsMeetingReminder = string.Empty;
                __defaultValueFromUpliners.wIsEventReminder = string.Empty;
                __defaultValueFromUpliners.wIsGiftReminder = string.Empty;
                __defaultValueFromUpliners.wIsInvitationReminder = string.Empty;
                __defaultValueFromUpliners.wIsBirthdayReminder = string.Empty;
                __defaultValueFromUpliners.wIsProvideRepaymentStatus = string.Empty;
                __defaultValueFromUpliners.wBirthdayMealPresentArrangement = string.Empty;
                __defaultValueFromUpliners.wTargetAchievedGift = string.Empty;
                __defaultValueFromUpliners.wEventInvitation = string.Empty;
                __defaultValueFromUpliners.wWaytoRemind = string.Empty;
                __defaultValueFromUpliners.wIsResponsibleForExpenses = string.Empty;
            }
        }
    }
}
