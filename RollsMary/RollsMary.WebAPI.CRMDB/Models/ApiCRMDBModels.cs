using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;
using RollsMary.Share.Helper;

namespace RollsMary.WebAPI.CRMDB.Models {

    // 1.0 Get Agent Information    
    public class CRMDB_GetAgentInfo : WsMsg {
        public string AgentCodeDisplay { get; set; }
        public string AgentCode { get; set; }
        public string AgentCode_Old { get; set; }
        public string AgentName { get; set; }
        public string AgentNickName { get; set; }
        public DateTime AgentCreateDate { get; set; }
        public DateTime? AgentBirthDate { get; set; }
        public string AgentSpoken { get; set; }
        public string UpAgentCodeDisplay { get; set; }
        public string AccountIdentity { get; set; }
        public string AccountLevel { get; set; }
        public decimal AccountTypePlayerRatio { get; set; }
        public decimal AccountTypeAgentRatio { get; set; }
        public string AccountRepresentativeMDGroup { get; set; }
        public string AccountRepresentativeMDAssistant { get; set; }
        public string AccountRepresentativeMDTel { get; set; }
        public string AccountRepresentativeBDGroup { get; set; }
        public string AccountRepresentativeBDAssistant { get; set; }
        public string AccountRepresentativeBDTel { get; set; }
        public string IsHighDeposit { get; set; }
        public string IsMonthInterest { get; set; }
        public string IsBlacklisted { get; set; }
        public string IsIOUTerminate { get; set; }
        public string IsMDStar { get; set; }
        public string AgentType { get; set; }
    }
    // 2.0 Get Agent Related Account
    public class CRMDB_GetAgentRelatedAccountLst : WsMsg {        
        public List<CRMDB_GetAgentRelatedAccount> data { get; set; }
        public CRMDB_GetAgentRelatedAccountLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<CRMDB_GetAgentRelatedAccount>();
        }

    }
    public class CRMDB_GetAgentRelatedAccount {
        public string AccountRole { get; set; }
        public string AgentCodeDisplay { get; set; }
        public string AccountIdentity { get; set; }
        public string AccountLevel { get; set; }
        public decimal AccountTypePlayerRatio { get; set; }
        public decimal AccountTypeAgentRatio { get; set; }
        public string  AgentType { get; set; }
    }

    // 3.0 Get Agent Tree View
    public class CRMDB_GetAgentTreeViewLst : WsMsg {
        public List<CRMDB_GetAgentTreeView> data { get; set; }
        public CRMDB_GetAgentTreeViewLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<CRMDB_GetAgentTreeView>();
        }
    }
    public class CRMDB_GetAgentTreeView {
        public int Level { get; set; }
        public string AgentCodeDisplay { get; set; }    
        public string AgentName { get; set; }     
        public string AccountIdentity { get; set; }
        public string AccountLevel { get; set; }
        public decimal AccountTypePlayerRatio { get; set; }
        public decimal AccountTypeAgentRatio { get; set; }       
    }

    // 4.0 Get Agent HS Check In
    public class CRMDB_GetAgentHSCheckInLst : WsMsg {
        public string StatusDescription { get; set; }
        public List<CRMDB_GetAgentHSCheckIn> data { get; set; }
        public CRMDB_GetAgentHSCheckInLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<CRMDB_GetAgentHSCheckIn>();
        }

    }
    public class CRMDB_GetAgentHSCheckIn {
        public string Period { get; set; }
        public decimal CheckInTimes { get; set; }        
    }

    // 5.0 Get Agent HS Rolling
    public class CRMDB_GetAgentHSRollingLst : WsMsg {
        public decimal AverageMonthlyRollingHKD { get; set; }
        public List<CRMDB_GetAgentHSRolling> data { get; set; }
        public CRMDB_GetAgentHSRollingLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<CRMDB_GetAgentHSRolling>();
        }

    }
    public class CRMDB_GetAgentHSRolling {
        public string Period { get; set; }
        public decimal RollingHKD { get; set; }
    }

    // 6.0 Get Agent HS Expense
    public class CRMDB_GetAgentHSExpenseLst : WsMsg {
        public decimal AverageMonthlyExpenseHKD { get; set; }
        public decimal NonSettleExpenseHKD { get; set; }
        public List<CRMDB_GetAgentHSExpense> data { get; set; }
        public CRMDB_GetAgentHSExpenseLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<CRMDB_GetAgentHSExpense>();
        }

    }
    public class CRMDB_GetAgentHSExpense {
        public string Type { get; set; }
        public decimal AccumulateEatTimes { get; set; }
        public decimal AccumulateEatExpenseHKD { get; set; }
    }

    // 7.0 Get Agent HS Win Loss
    public class CRMDB_GetAgentHSWinLoss : WsMsg {     
       public decimal AccoumulateWinLossRatio { get; set; }       
    }

    // 8.0 Get Agent HS Credit
    public class CRMDB_GetAgentHSCreditLst : WsMsg {
        public List<CRMDB_GetAgentHSCredit> data { get; set; }
        public CRMDB_GetAgentHSCreditLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<CRMDB_GetAgentHSCredit>();
        }
    }

    public class CRMDB_GetAgentHSCredit {
        public string Code { get; set; }
        public string LabelDescription { get; set; }
        public string TextColor { get; set; }
        public string BGColor { get; set; }
    }

    // 9.0 Get Last x Trans of Agent In House Summary 對上x次的入場記錄
    public class AgentSummaryPlaceLst : WsMsg {
        public int? num_customer_in { get; set; }
        public int? num_customer_out { get; set; }
        public int? num_customer_total { get; set; }     
        public List<RollingCageTotalLst> rolling_cage_total { get; set; }

        public List<AgentSummaryPlace> data { get; set; }


        public AgentSummaryPlaceLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            rolling_cage_total = new List<RollingCageTotalLst>();
            data = new List<AgentSummaryPlace>();
        }
    }
    public class RollingCageTotalLst {
        public string currency_code { get; set; }
        public decimal rolling { get; set; }
    }

    public class AgentSummaryPlace {
        public string company_no_TT { get; set; }
        public int? company_no { get; set; }
        public string company_name { get; set; }
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public string customer_name { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public string currency_name { get; set; }
        public decimal rolling { get; set; }
        public decimal win_loss { get; set; }
        public DateTime? checkin_time { get; set; }
        public DateTime? exit_time { get; set; }
        public string is_bplay { get; set; }
        public string is_telebet { get; set; }
        public string is_operate { get; set; }
        public int customer_count { get; set; }
        public List<CustWinLossRemarkLst> capital_remark { get; set; }
        public AgentSummaryPlace() {
            capital_remark = new List<CustWinLossRemarkLst>();
        }
    }
    public class CustWinLossRemarkLst {
        public DateTime? datetime { get; set; }
        public string type_TT { get; set; }
        public string type { get; set; }
        public string remark { get; set; }
    }

    // 10.0 Get Agent Last Tran
    public class CRMDB_GetAgentLastTran : WsMsg {
        public string TranDesc { get; set; }
        public DateTime LastDateTime { get; set; }        
       
    }

    // 11.0 Get Agent Check In By Cage
    public class CRMDB_GetAgentCheckInByCageLst : WsMsg {
        public List<CRMDB_GetAgentCheckInByCage> data { get; set; }
        public CRMDB_GetAgentCheckInByCageLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<CRMDB_GetAgentCheckInByCage>();
        }
    }

    public class CRMDB_GetAgentCheckInByCage {
        public int CompNo { get; set; }
        public string CompanyName { get; set; }
        public int NoOfCheckIn { get; set; }        
    }

    // 12.0 Get Agent Follow 跟進組別
  
    public class CRMDB_GetAgentFollowLst : WsMsg {
        public List<CRMDB_GetFollowTeam> DataSet_Team { get; set; }
        public CRMDB_GetAgentFollowLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();            
            DataSet_Team = new List<CRMDB_GetFollowTeam>();
        }
    }

    public class CRMDB_GetFollowTeam {
        public string TeamName { get; set; }
        public string DepartmentName { get; set; }
        public List<CRMDB_GetFollowTeamMember> DataSet_Member { get; set; }
        public CRMDB_GetFollowTeam() {
            DataSet_Member = new List<CRMDB_GetFollowTeamMember>();
        }
    }
    public class CRMDB_GetFollowTeamMember {        
        public string MemberName { get; set; }
        public string Status { get; set; }        
    }
}