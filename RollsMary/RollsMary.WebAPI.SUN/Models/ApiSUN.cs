using Newtonsoft.Json;
using RollsMary.Share.Helper;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Models {



    public class GetAgentSummaryRt {
        [JsonProperty(PropertyName = "agent_codein")]
        public string pAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "yearmth")]
        public string pYearMth { get; set; }
        [JsonProperty(PropertyName = "type")]
        public string pType { get; set; } //2018-05-31 OP#19539  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 轉碼類型
    }





    // 1.1   Get Agent(戶口信息)
    public class AgentInfoLst : WsMsg {
        public List<AgentInfo> data { get; set; }
        public AgentInfoLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<AgentInfo>();
        }
    }

    public class AgentInfo {
        public string acsid { get; set; }
        public string agent_type { get; set; }
        public string agent_code_in { get; set; }
        public string account_type_code { get; set; }
        public string old_agent_code { get; set; }
        public string agent_code { get; set; }
        public string agent_cn_name { get; set; }
        public string agent_en_name { get; set; }
        public string sex { get; set; }
        public string account_type_name { get; set; }
        public string account_subtype_name { get; set; }
        public char highly_valued { get; set; }
        public string card_no { get; set; }
        public string nationality { get; set; }
        public DateTime? birth_date { get; set; }
        public string id_card_no { get; set; }
        public string id_card_type { get; set; }
        public string tel_code { get; set; }
        public string tel { get; set; }
        //public string tel_status { get; set; }
        public string bindingSunApp { get; set; }
        public string tel_status { get; set; }
        public string sms_language { get; set; }
        public string status { get; set; }
        public string location { get; set; }
        public int company_no { get; set; }
        public string company_name { get; set; }
        public string agent_tiers { get; set; }
        public char is_activate_poker { get; set; }
        public string mthend_account_type_name { get; set; }
        public string mthend_account_subtype_name { get; set; }
        public string mthend_account_type_code { get; set; }
        public char? arrears_100_days { get; set; }
        public DateTime? membership_due_dateTime { get; set; }
        public DateTime? membership_level_dueDateTime { get; set; }
        public char? bigPlayer_1000 { get; set; }
        public char? bigPlayer_3000 { get; set; }
        public char? bigPlayer_5000 { get; set; }

        public List<AgentFollower> agentFollower { get; set; }
    }
    public class AgentFollower {
        public List<MdMainFollowerGroup> mdMainFollowerGroup { get; set; }
        public List<VipMainFollowerGroup> vipMainFollowerGroup { get; set; }
    }
    public class MdMainFollowerGroup {
        public string mdMainFollwer { get; set; }
    }
    public class VipMainFollowerGroup {
        public string vipMainFollwer { get; set; }

    }
    public class AgentFollowerList {
        public string wAgentCodeIn { get; set; }
    }


    // 1.2   Get Agent Summary (戶口概況)
    public class AgentSummaryLst : WsMsg {
        public List<AgentSummary> data { get; set; }

        public AgentSummaryLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentSummary>();
        }
    }

    public class AgentSummary {
        public string agent_codein { get; set; }
        public string currency_code { get; set; }
        public string currency_code_TT { get; set; }
        public decimal marker { get; set; }
        public decimal marker_overdue { get; set; }
        public decimal penalty_interest { get; set; }
        public decimal saving_balance { get; set; }
        public decimal savingbill_balance { get; set; }
        public decimal monthly_deposit { get; set; }
        public decimal capital_deposit { get; set; }
        public decimal rolling_self { get; set; }
        public decimal rolling_sub { get; set; }
        // public decimal points_share { get; set; }
        // public decimal points_nonshare { get; set; }
        // public decimal points_bonus { get; set; }
        public decimal win_loss_self { get; set; }
        public decimal win_loss_sub { get; set; }
        // public decimal expense { get; set; }
        public decimal freeze_deposit { get; set; }
        // public decimal freeze_marker_total { get; set; }
        public decimal freeze_marker_self { get; set; }
        // public decimal freeze_marker_sub { get; set; }
        public decimal rolling_instant_self { get; set; }
        public decimal rolling_instant_sub { get; set; }

        //2018-05-29 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
        public string type { get; set; }
    }

    //1.3   Get Agent Rolling Detail (戶口概況- 轉碼明細) 
    //1.4   Get Agent Win Loss Detail(戶口概況-上下數明細)
    public class AgentSummaryDtlLst : WsMsg {
        public List<AgentSummaryDtl> data { get; set; }

        public AgentSummaryDtlLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentSummaryDtl>();
        }
    }

    public class AgentSummaryDtl {
        public DateTime? date { get; set; }
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public string currency_name { get; set; }
        public decimal amount { get; set; }
        //2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
        public string type { get; set; }
    }
    // 1.5 Agent Card Balance  (戶口結餘)
    public class AgentCardBalLst : WsMsg {
        public List<AgentCardBal> data { get; set; }

        public AgentCardBalLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentCardBal>();
        }
    }
    public class AgentCardBal {
        public decimal amount { get; set; }
        public string currency_code { get; set; }
    }

    // 1.6   Get Agent Summary (戶口概況)
    public class AgentSavingDetailLst : WsMsg {
        public List<AgentSavingDetail> data { get; set; }
        public AgentSavingDetailLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<AgentSavingDetail>();
        }
    }
    public class AgentSavingDetail {
        public string depositor_name { get; set; }
        public string company_no_TT { get; set; }
        public int? company_no { get; set; }
        public string company_name { get; set; }
        public DateTime? process_time { get; set; }
        public string process_type_TT { get; set; }
        public string process_type_code { get; set; }
        public string process_type { get; set; }
        public string deposit_type_code_TT { get; set; }
        public string deposit_type_code { get; set; }
        public string deposit_type { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal amount { get; set; }
        public decimal balance { get; set; }
        public string update_by_name { get; set; }
        public string remark { get; set; }
    }
    // 1.7   Get Agent Expense Detail (戶口消費明細)
    public class AgentExpenseDetailLst : WsMsg {
        public List<AgentExpenseDetail> data { get; set; }
        public AgentExpenseDetailLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<AgentExpenseDetail>();
        }
    }
    public class AgentExpenseDetail {
        public DateTime? process_time { get; set; }
        public string customer_Name { get; set; }
        public string exp_type { get; set; }

        public string company_no_TT { get; set; }
        public int? company_no { get; set; }
        public string company_name { get; set; }
        public string voucher_no { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal amount { get; set; }
        public string expense_type_code_TT { get; set; }
        public string expense_type_code { get; set; }
        public string expense_type { get; set; }
        public string shop_name { get; set; }
        public string bonus_point_type_TT { get; set; }
        public int bonus_point_type { get; set; }
        public string cage_code_in_TT { get; set; }
        public string cage_code_in { get; set; }
        public string cage_name { get; set; }
    }

    // 1.8   Get Agent B/F Detail Summary (本月積分明細)
    public class AgentPointDtlByMthLst : WsMsg {
        public List<AgentPointDtlByMth> data { get; set; }
        public AgentPointDtlByMthLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<AgentPointDtlByMth>();
        }
    }
    public class AgentPointDtlByMth {
        public string company_no_TT { get; set; }
        public int? company_no { get; set; }
        public string company_name { get; set; }
        public string agent_codein { get; set; }
        public string agent_code { get; set; }
        public string agent_Name { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal point_amount { get; set; }
        public decimal rolling_amount { get; set; }
    }

    //1.9  Get Agent B/F Point Detail Summary  累計積分狀況明細 
    public class AgentBFSummaryPointLst : WsMsg {
        public List<AgentBFSummaryPoint> data { get; set; }
        public AgentBFSummaryPointLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<AgentBFSummaryPoint>();
        }
    }
    public class AgentBFSummaryPoint {
        public string period { get; set; }
        public string company_no_TT { get; set; }
        public int? company_no { get; set; }
        public string company_name { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal point_amount { get; set; }
        public string expiry_yearmth { get; set; }
        public string cage_code_in_TT { get; set; }
        public string cage_code_in { get; set; }
        public string cage_name { get; set; }

    }


    //1.10  Get Agent B/F Expense Detail Summary 欠前消費明細
    public class AgentBFSummaryExpLst : WsMsg {
        public List<AgentBFSummaryExp> data { get; set; }
        public AgentBFSummaryExpLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<AgentBFSummaryExp>();
        }
    }
    public class AgentBFSummaryExp {
        public string period { get; set; }
        public string exp_type { get; set; }
        public string company_no_TT { get; set; }
        public int? company_no { get; set; }
        public string company_name { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal amount { get; set; }
        public string cage_code_in_TT { get; set; }
        public string cage_code_in { get; set; }
        public string cage_name { get; set; }
    }

    // 1.11   Get Agent Point Summary (積分概況)
    public class AgentPointLst : WsMsg {
        public List<AgentPoint> data { get; set; }
        public AgentPointLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<AgentPoint>();
        }
    }
    public class AgentPoint {
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal share_netpoint { get; set; }
        public decimal share_point { get; set; }
        public decimal share_current_exp { get; set; }
        public decimal share_bfexp { get; set; }
        public decimal nonshare_netpoint { get; set; }
        public decimal nonshare_point { get; set; }
        public decimal nonshare_current_exp { get; set; }
        public decimal nonshare_bfexp { get; set; }
    }

    //1.12  Get Freeze Deposit Detail(凍結存款明細)
    public class FreezeDepositDtlLst : WsMsg {
        public List<FreezeDepositDtl> data { get; set; }
        public FreezeDepositDtlLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<FreezeDepositDtl>();
        }
    }
    public class FreezeDepositDtl {
        public string process_type_TT { get; set; }
        public string process_type { get; set; }
        public DateTime? process_time { get; set; }
        public string company_no_TT { get; set; }
        public int? company_no { get; set; }
        public string company_name { get; set; }
        public string depositor { get; set; }
        public string reference_no { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal freeze_deposit { get; set; }
        public string remark { get; set; }
    }

    // 1.12   Get Agent Commission (戶口概況)
    public class AgentCommissionLst : WsMsg {
        public List<AgentCommission> data { get; set; }

        public AgentCommissionLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentCommission>();
        }
    }

    public class AgentCommission {
        public string agent_codein { get; set; }
        public string currency_code { get; set; }
        public string currency_code_TT { get; set; }
        public decimal commission { get; set; }
    }


    // 1.13   Get Agent Summary In HKD (戶口概況-折算成HKD)
    public class AgentSummaryInHKDLst : WsMsg {
        public List<AgentSummaryInHKD> data { get; set; }
        public AgentSummaryInHKDLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<AgentSummaryInHKD>();
        }
    }

    public class AgentSummaryInHKD {
        public string agent_codein { get; set; }
        public string currency_code { get; set; }
        public decimal capital_deposit { get; set; }
        public decimal deposit { get; set; }
        public decimal rolling { get; set; }
        public decimal win_loss { get; set; }
        public decimal expense { get; set; }
        // 還原 20180313 API(OP#11788) 積分消費分拆卡消費和加入八折邏輯顯示
        ////API(OP#11788) 積分消費分拆卡消費和加入八折邏輯顯示 20180224
        //public decimal shareNetPoint { get; set; }
        ////API(OP#11788) 積分消費分拆卡消費和加入八折邏輯顯示 20180224
        //public decimal nonShareNetPoint { get; set; }

        //2018-05-29 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
        public string type { get; set; }
    }

    // 1.14   Get Agent Marker In HKD (戶口總貸款-折算成HKD)
    public class AgentMarkerInHKDLst : WsMsg {
        public List<AgentMarkerInHKD> data { get; set; }
        public AgentMarkerInHKDLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<AgentMarkerInHKD>();
        }
    }

    public class AgentMarkerInHKD {
        public string agent_codein { get; set; }
        public string currency_code { get; set; }
        public decimal marker { get; set; }
    }

    // 1.15   Get Agent Net Point In HKD (戶口積分餘額-折算成HKD)
    public class AgentNetPointInHKDLst : WsMsg {
        public List<AgentNetPointInHKD> data { get; set; }
        public AgentNetPointInHKDLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<AgentNetPointInHKD>();
        }
    }

    public class AgentNetPointInHKD {
        public string agent_codein { get; set; }
        public string currency_code { get; set; }
        public decimal net_point { get; set; }

        //20180516 OP#18500 API 1.15 GetAgentNetPointInHKD 加兩個return 1. 共用積分餘額 [share_point_remain] 2. 永利積分餘額 [nonshare_point_remain] [branch: GZ-LitterTask]
        public decimal share_point_remain { get; set; }
        public decimal nonshare_point_remain { get; set; }
    }
    // 1.16  Get CHIPI Detail (存單明細)
    public class CHIPIDtlLst : WsMsg {
        public List<CHIPIData> data { get; set; }
        public CHIPIDtlLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<CHIPIData>();
        }
    }

    public class CHIPIData {
        public string process_type_TT { get; set; }
        public string process_type { get; set; }
        public DateTime? process_time { get; set; }
        public string company_no_TT { get; set; }
        public int company_no { get; set; }
        public string company_name { get; set; }
        public string depositor { get; set; }
        public string reference_no { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal freeze_deposit { get; set; }
        public string remark { get; set; }

    }

    //1.17 OP#21934 Feature [一熊API] 特批佣金差額
    public class AgentSpecDiffCommissionLst : WsMsg {
        public List<AgentSpecDiffCommission> data { get; set; }

        public AgentSpecDiffCommissionLst() {
            base.Reset();
            data = new List<AgentSpecDiffCommission>();
        }
    }
    public class AgentSpecDiffCommission {
        public string agent_codein { get; set; }
        public string currency_code { get; set; }
        public string currency_code_TT { get; set; }
        public decimal diff_commission { get; set; }
    }

    //1.18 
    public class AgentSpecDiffCommDetailByTypeLst : WsMsg {
        public List<AgentSpecDiffCommDetailByType> data { get; set; }
    }
    public class AgentSpecDiffCommDetailByType {
        public string iou_type_TT { get; set; }
        public string iou_type { get; set; }
        public string marker_type_TT { get; set; }
        public string marker_type { get; set; }
        public DateTime? datetime { get; set; }
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal amount { get; set; }
        public decimal diff_amount { get; set; }
        public string reference_no { get; set; }
        public int credit_day { get; set; }
        public int passed_day { get; set; }
        public string borrower { get; set; }
        public decimal outstanding { get; set; }
        public string company_no_TT { get; set; }
        public int? company_no { get; set; }
        public string company_name { get; set; }
        public string update_by_name { get; set; }
        public char is_expired { get; set; }
        public decimal penalty { get; set; }
        public string remark { get; set; }
    }

    // 2.1   Get Share Dashboard Top10 Rolling (戶口簡報-十大股東組轉碼)
    public class ShareRollingRankLst : WsMsg {
        public List<ShareRollingRank> data { get; set; }

        public ShareRollingRankLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<ShareRollingRank>();
        }
    }

    public class ShareRollingRank {
        public int rank { get; set; }
        public string share_group_TT { get; set; }
        public string share_group { get; set; }
        public string share_name { get; set; }
        public decimal rolling { get; set; }
    }

    // 2.2   Get Agent Dashboard Top5 Rolling (戶口簡報-五大下線轉碼)
    public class AgentRollingRankLst : WsMsg {
        public List<AgentRollingRank> data { get; set; }

        public AgentRollingRankLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentRollingRank>();
        }
    }

    public class AgentRollingRank {
        public int rank { get; set; }
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public decimal rolling { get; set; }
    }

    // 2.3   Get Agent Dashboard Top5 Active (戶口簡報-五大最活躍戶口)
    public class AgentCheckInRankLst : WsMsg {
        public List<AgentCheckInRank> data { get; set; }

        public AgentCheckInRankLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentCheckInRank>();
        }
    }

    public class AgentCheckInRank {
        public int rank { get; set; }
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public decimal checkin_count { get; set; }
    }

    // 2.4   Get Agent Dashboard Top5 Win / Loss (戶口簡報-五大下線贏/輸)
    public class AgentWinlossRankLst : WsMsg {
        public List<AgentWinlossRank> data { get; set; }

        public AgentWinlossRankLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentWinlossRank>();
        }
    }

    public class AgentWinlossRank {
        public int rank { get; set; }
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public decimal win_loss { get; set; }
    }

    // 2.5   Get Agent Dashboard Top5 Marker (戶口簡報-五大下線貸款)
    public class AgentIOURankLst : WsMsg {
        public List<AgentIOURank> data { get; set; }

        public AgentIOURankLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentIOURank>();
        }
    }

    public class AgentIOURank {
        public int rank { get; set; }
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public decimal marker { get; set; }
    }

    // 3.1   Get Agent In House Summary (戶口動態)
    public class AgentSummaryPlaceLst : WsMsg {
        public int? num_customer_in { get; set; }
        public int? num_customer_out { get; set; }
        public int? num_customer_total { get; set; }
        /* public decimal rolling_cage_total {
             get {
                 return data.Sum(s => s.rolling);
             }
         }*/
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
        public string cage_code_in_TT { get; set; }
        public string cage_code_in { get; set; }
        public string cage_name { get; set; }
        //public string capital_remark { get; set; }
        public string type { get; set; }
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

    public class RollingCageTotalLst {
        public string currency_code { get; set; }
        public decimal rolling { get; set; }
        public string type { get; set; }
    }
    // 3.2   Get Agent In House Summary By Cage (戶口動態 -ALL)
    public class AgentSummaryPlaceByCageLst : WsMsg {
        public List<AgentSummaryPlaceByCage> data { get; set; }

        public AgentSummaryPlaceByCageLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentSummaryPlaceByCage>();
        }
    }

    public class AgentSummaryPlaceByCage {
        public string company_no_TT { get; set; }
        public int? company_no { get; set; }
        public string company_name { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal rolling { get; set; }
        public string cage_code_in_TT { get; set; }
        public string cage_code_in { get; set; }
        public string cage_name { get; set; }
        //2018-05-29 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
        public string type { get; set; }
    }


    // 4.1   Get Agent Marker Summary (貸款批額)
    public class AgentSummaryIOULst : WsMsg {
        public List<AgentSummaryIOU> data { get; set; }

        public AgentSummaryIOULst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentSummaryIOU>();
        }
    }

    public class AgentSummaryIOU {
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal credit_total { get; set; }
        public decimal credit { get; set; }
        public decimal credit_operate { get; set; }
        public decimal credit_foreign { get; set; }
        public decimal credit_capital { get; set; }
        public decimal credit_mthinterest { get; set; }
        public decimal credit_mastercasino { get; set; }
        public decimal credit_cashloan { get; set; }
        public decimal marker_total { get; set; }
        public decimal marker { get; set; }
        public decimal marker_under { get; set; }
        public decimal marker_overdue_total { get; set; }
        public decimal marker_overdue { get; set; }
        public decimal marker_overdue_under { get; set; }
        public decimal penalty_interest_total { get; set; }
        public decimal penalty_interest { get; set; }
        public decimal penalty_interest_under { get; set; }
        public decimal freeze_marker_total { get; set; }
        public decimal freeze_marker_self { get; set; }
        public decimal freeze_marker_sub { get; set; }
        public decimal freeze_penalty_total { get; set; }
        public decimal freeze_penalty { get; set; }
        public decimal freeze_penalty_sub { get; set; }
    }

    // 4.2   Get Agent Marker Detail by Type (貸款批額-Marker明細)
    public class AgentSummaryIOUDtlLst : WsMsg {
        public List<AgentSummaryIOUDtl> data { get; set; }

        public AgentSummaryIOUDtlLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentSummaryIOUDtl>();
        }
    }

    public class AgentSummaryIOUDtl {
        public string iou_type_TT { get; set; }
        public string iou_type { get; set; }
        public string marker_type_TT { get; set; }
        public string marker_type { get; set; }
        public DateTime? datetime { get; set; }
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal amount { get; set; }
        public string reference_no { get; set; }
        public int credit_day { get; set; }
        public int passed_day { get; set; }
        public string borrower { get; set; }
        public decimal outstanding { get; set; }
        public string company_no_TT { get; set; }
        public int? company_no { get; set; }
        public string company_name { get; set; }
        public string update_by_name { get; set; }
        public char is_expired { get; set; }
        public decimal penalty { get; set; }
        public DateTime? ioupenalty_ch_expirydate { get; set; }
        public string remark { get; set; }
    }

    // 4.3  Get Agent Credit Interest Calc  (貸款批額-計算利息小工具)
    public class AgentInterest : WsMsg {
        public decimal interest { get; set; }
        public AgentInterest() {
            this.Reset();
        }
    }
    // 4.4   Get Agent Penalty Detail (貸款批額--罰息明細)
    public class PenaltySummaryLst : WsMsg {
        public List<PenaltySummary> data { get; set; }

        public PenaltySummaryLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<PenaltySummary>();
        }
    }

    public class PenaltySummary {
        public string trantype_TT { get; set; }
        public string trantype { get; set; }
        public DateTime? datetime { get; set; }
        public string borrower { get; set; }
        public string reference_no { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal amount { get; set; }
        public decimal penalty_amount { get; set; }
    }

    // 4.5   Get Freeze Marker Detail 凍結貸款 明細
    public class FreezeMarkerDtlLst : WsMsg {
        public List<FreezeMarkerDtl> data { get; set; }
        public FreezeMarkerDtlLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<FreezeMarkerDtl>();
        }
    }
    public class FreezeMarkerDtl {
        public string process_type_TT { get; set; }
        public string process_type { get; set; }
        public DateTime? process_date { get; set; }
        public string agent_codein { get; set; }
        public string agent_code { get; set; }
        public string agent_name { get; set; }
        public string company_no_TT { get; set; }
        public int? company_no { get; set; }
        public string company_name { get; set; }
        public string reference_no { get; set; }
        public string currency_code { get; set; }
        public string currency_code_TT { get; set; }
        public string marker_type_TT { get; set; }
        public string marker_type { get; set; }
        public string iou_type { get; set; }
        public decimal freeze_marker { get; set; }
        public int freeze_day { get; set; }
        public decimal penalty_amount { get; set; }
        public string remark { get; set; }
    }
    // 4.6  凍結罰息明細
    public class FreezePenaltySummaryLst : WsMsg {
        public List<FreezePenaltySummary> data { get; set; }
        public FreezePenaltySummaryLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<FreezePenaltySummary>();
        }
    }

    public class FreezePenaltySummary {
        public string agent_code { get; set; }
        public string agent_name { get; set; }

        public string iou_agent_code { get; set; }

        public string iou_agent_name { get; set; }

        public string reference_no { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal freeze_amount { get; set; }
        public decimal penalty_freeze_amount { get; set; }
    }

    // 5.1   Get Daily Foreign Exchange Rates (即日貨幣兌換)
    public class CurrencyRateLst : WsMsg {
        public List<CurrencyRate> data { get; set; }

        public CurrencyRateLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<CurrencyRate>();
        }
    }

    public class CurrencyRate {
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal exchange_rate { get; set; }
    }
    /*
        // 6. Report return object
        public class ReportRtn : WsMsg {
            public ReportRtn() {
                this.Reset();
            }
        }
    */
    // 7.1 SMS Settting
    public class SMSNotifySettingLst : WsMsg {
        public List<SMSNotifySetting> data { get; set; }

        public SMSNotifySettingLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<SMSNotifySetting>();
        }
    }
    // 7.2 Set SMS Settting
    public class SMSSetNotifySettingLst {
        public string agent_codein { get; set; }
        public List<SMSNotifySetting> data { get; set; }

        public SMSSetNotifySettingLst() {
            data = new List<SMSNotifySetting>();
        }
    }
    public class SMSNotifySetting {
        public string GroupID { get; set; }
        public string Type { get; set; }
        public string Status { get; set; }
    }
    public class SMSSetNotifySetting {
        public string wGroupID { get; set; }
        public string wType { get; set; }
        public string wStatus { get; set; }
    }
    // Request return
    public class RequestRtn : WsMsg {
        public RequestRtn() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
        }
    }
    // 7.3   Get Agent SMS (SMS 查詢)
    public class AgentSMSLst : WsMsg {
        public List<AgentSMS> data { get; set; }

        public AgentSMSLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentSMS>();
        }
    }

    public class AgentSMS {
        public string sms_type_TT { get; set; }
        public string sms_type { get; set; }
        public string sms_grp_TT { get; set; }
        public string sms_grp { get; set; }
        public DateTime? datetime { get; set; }
        public string company_no_TT { get; set; }
        public int company_no { get; set; }
        public string company_name { get; set; }
        public string sms_message { get; set; }
    }

    // 7.4   Get Agent SMS By Phone No. (SMS 查詢 依開Phone No.)
    public class AgentSMSByPhoneNoLst : WsMsg {
        public List<AgentSMSByPhoneNo> data { get; set; }

        public AgentSMSByPhoneNoLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentSMSByPhoneNo>();
        }
    }
    public class AgentSMSByPhoneNo {
        public string agent_codein { get; set; }
        public string sms_type_TT { get; set; }
        public string sms_type { get; set; }
        public string sms_grp_TT { get; set; }
        public string sms_grp { get; set; }
        public DateTime? datetime { get; set; }
        public string company_no_TT { get; set; }
        public int company_no { get; set; }
        public string company_name { get; set; }
        public string sms_message { get; set; }
    }

    //  Get Agent SMS By Phone No By Sequence. (SMS 查詢 依 Phone No.)
    public class AgentSMSByPhoneNoBySequenceLst : WsMsg {
        public List<AgentSMSByPhoneNoBySequence> data { get; set; }

        public AgentSMSByPhoneNoBySequenceLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentSMSByPhoneNoBySequence>();
        }
    }
    public class AgentSMSByPhoneNoBySequence {
        public string agent_codein { get; set; }
        public string sms_type_TT { get; set; }
        public string sms_type { get; set; }
        public string sms_grp_TT { get; set; }
        public string sms_grp { get; set; }
        public DateTime? datetime { get; set; }
        public string company_no_TT { get; set; }
        public int company_no { get; set; }
        public long messageid { get; set; }
        public string company_name { get; set; }
        public string sms_message { get; set; }
    }

    // 7.5   Get Sub Agent Level Info (下線列表)
    public class SubAgentLevelInfoLst : WsMsg {
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public int agent_level { get; set; }
        public int level { get; set; }
        public int sub_under { get; set; }
        public int sub_under_total { get; set; }
        public List<SubAgentLevelInfo> data { get; set; }
        public SubAgentLevelInfoLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<SubAgentLevelInfo>();
        }
    }
    public class SubAgentLevelInfo {
        public string agent_code_uplevel { get; set; }
        public string agent_codein_uplevel { get; set; }
        public string agent_name_uplevel { get; set; }
        public int agent_level_uplevel { get; set; }
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public int agent_level { get; set; }
        public int level { get; set; }
        public int sub_under { get; set; }
        public int sub_under_total { get; set; }
        public DateTime? agent_signup_datetime { get; set; }
    }

    // 8.1   Get Sub Agent By Create Date (下線管理列表-依開戶日期)
    public class SubAgentInfoLst : WsMsg {
        public string agent_codein_up { get; set; }
        public string agent_code_up { get; set; }
        public string agent_name_up { get; set; }
        public int? agent_level_up { get; set; }
        public List<SubAgentInfo> data { get; set; }

        public SubAgentInfoLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<SubAgentInfo>();
        }
    }

    public class SubAgentInfo {
        public string agent_code_uplevel { get; set; }
        public string agent_codein_uplevel { get; set; }
        public string agent_name_uplevel { get; set; }
        public int? agent_level_uplevel { get; set; }

        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public DateTime? create_date { get; set; }
        public int? agent_level { get; set; }
        //public string nationality { get; set; }
        //public string gender { get; set; }
        //public string account_type { get; set; }
        //public string id_no { get; set; }
        //public string phone_no { get; set; }
        //public string sms_no { get; set; }
        //public string sms_no_rolling { get; set; }
    }

    // 8.2   Get Sub Agent By Create Date (下線管理列表-依開戶日期)
    public class AgentInfoByTypeLst : WsMsg {
        public List<AgentInfoByType> data { get; set; }
        public string agent_codein_up { get; set; }
        public string agent_code_up { get; set; }
        public string agent_name_up { get; set; }
        public int? agent_level_up { get; set; }

        public AgentInfoByTypeLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentInfoByType>();
        }
    }

    public class AgentInfoByType {
        public string agent_code_uplevel { get; set; }
        public string agent_codein_uplevel { get; set; }
        public string agent_name_uplevel { get; set; }
        public int? agent_level_uplevel { get; set; }
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public int? agent_level { get; set; }
        public string agent_name { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        //20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
        public string type { get; set; }
        public decimal amount { get; set; }
        public DateTime? latest_transaction_datetime { get; set; }
    }
    // 8.2.1  Get Sub Agent Detail Latest (下線管理列表-各種類型)
    public class SubAgentInfoSummaryLst : WsMsg {
        public List<SubAgentInfoSummary> data { get; set; }

        public SubAgentInfoSummaryLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<SubAgentInfoSummary>();
        }
    }
    public class SubAgentInfoSummary {
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal iou_amount { get; set; }
        public decimal penality_amount { get; set; }
        public decimal penality_operate_amount { get; set; }
        public decimal penality_foreign_amount { get; set; }
        public decimal operate_amount { get; set; }
        public decimal foreign_amount { get; set; }
        public decimal rolling_amount { get; set; }
        public decimal commission_amount { get; set; }
        public decimal sharepoint { get; set; }
        public decimal nonsharepoint { get; set; }
    }

    // 8.3   Get Sub Agent Information(下線管理 – 下線戶口資料)
    public class AgentInfoDtl : WsMsg {

        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public string nationality_code_TT { get; set; }
        public string nationality_code { get; set; }
        public string nationality { get; set; }
        public string gender { get; set; }
        public string account_type_code_TT { get; set; }
        public string account_type_code { get; set; }
        public string account_type { get; set; }

        public string agent_tiers { get; set; }
        public string id_no { get; set; }
        public DateTime? create_date { get; set; }
        public string phone_no { get; set; }
        public string sms_no { get; set; }
        public string sms_no_rolling { get; set; }

        public AgentInfoDtl() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }
    }

    //8.3.1   Get Sub Agent Level Info (上線列表)
    public class AgentLevelInfoLst : WsMsg {
        public List<AgentLevelInfo> data { get; set; }

        public AgentLevelInfoLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentLevelInfo>();
        }
    }

    public class AgentLevelInfo {
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public int? agent_level { get; set; }
        public DateTime? agent_signup_datetime { get; set; }
    }

    // 8.4  Get Sub Agent ID Copy(下線管理 – 下線戶口資料 – 證件副本)
    public class AgentIDCopy {
        //public string nationality { get; set; }
    }

    // 8.5   Get Sub Agent Credit (下線管理 – 下線戶口資料 – 批額資料)
    public class AgentCreditLst : WsMsg {
        public List<AgentCredit> data { get; set; }

        public AgentCreditLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentCredit>();
        }
    }

    public class AgentCredit {
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal credit { get; set; }
        public decimal credit_operate { get; set; }
        public decimal credit_foreign { get; set; }
        public decimal credit_capital { get; set; }
        public decimal month_interest { get; set; }
        public decimal marker { get; set; }
        public decimal credit_balace { get; set; }
    }

    // 8.6   Get Sub Agent Rolling By Months (下線管理 – 下線戶口資料 – 最近3個月轉碼)
    public class AgentRollingByMonthLst : WsMsg {
        public List<AgentRollingByMonth> data { get; set; }

        public AgentRollingByMonthLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentRollingByMonth>();
        }
    }
    public class AgentRollingByMonth {
        public int month { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        //20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
        public string type { get; set; }
        public decimal rolling { get; set; }
    }

    //8.7   Get Sub Agent Penalty List(下線管理 –下線罰息)
    public class AgentPenaltyLst : WsMsg {
        public List<AgentPenalty> data { get; set; }

        public AgentPenaltyLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentPenalty>();
        }
    }
    public class AgentPenalty {

        public string agent_codein { get; set; }
        public string penalty_type_TT { get; set; }
        public string penalty_type { get; set; }
        public DateTime? datetime { get; set; }
        public string borrower { get; set; }
        public string reference_no { get; set; }
        public string company_no_TT { get; set; }
        public int? company_no { get; set; }
        public string company_name { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal amount { get; set; }
        public decimal penalty { get; set; }

    }
    //8.8   Get IOU Record History (下線管理 –詳細罰息)
    public class IOURecordHistLst : WsMsg {
        public List<IOURecordHist> data { get; set; }

        public IOURecordHistLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<IOURecordHist>();
        }
    }
    public class IOURecordHist {
        public DateTime? datetime { get; set; }
        public decimal penalty { get; set; }
        public decimal amount { get; set; }


    }
    // 9.1   Get Sub Agent Marker (下線管理 - 下線貸款)
    public class AgentMarkerLst : WsMsg {
        public List<AgentMarker> data { get; set; }
        public string currency_code { get; set; }
        public string marker_total { get; set; }

        public AgentMarkerLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentMarker>();
        }
    }

    public class AgentMarker {
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public string iou_type_TT { get; set; }
        public string iou_type { get; set; }
        public string marker_type_TT { get; set; }
        public string marker_type { get; set; }
        public DateTime? marker_datetime { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal marker { get; set; }
        public string reference_no { get; set; }
        public int credit_day { get; set; }
        public int passed_day { get; set; }
        public string borrower { get; set; }
        public decimal outstanding { get; set; }
        public string company_no_TT { get; set; }
        public int? company_no { get; set; }
        public string company_name { get; set; }
        public string update_by_name { get; set; }
        public char is_expired { get; set; }
        public decimal penalty { get; set; }
        public string remark { get; set; }
    }

    // 9.2   Get Sub Agent Rolling (下線管理 - 下線轉碼)
    public class AgentRollingLst : WsMsg {
        public string currency_code { get; set; }
        public decimal rolling_total {
            get {
                return data.Sum(s => s.rolling);
            }
        }

        public List<AgentRolling> data { get; set; }
        public AgentRollingLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentRolling>();
        }
    }

    public class AgentRolling {
        public int company_no { get; set; }
        public string company_no_TT { get; set; }
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        //20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
        public string type { get; set; }

        public decimal rolling { get; set; }
        public decimal win_loss { get; set; }
        public DateTime? checkin_time { get; set; }
        public DateTime? exit_time { get; set; }
        public string customer_name { get; set; }
        public string cage_code_in_TT { get; set; }
        public string cage_code_in { get; set; }
        public string cage_name { get; set; }
    }
    // 9.3  Get Sub Agent IOU Summary (下線管理-貸款概覽/營運概覽/海外概覽)
    public class IOUSummaryLst : WsMsg {

        public List<IOUSummary> data { get; set; }
        public IOUSummaryLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<IOUSummary>();
        }
    }
    public class IOUSummary {
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string agent_name { get; set; }
        public decimal iou_amount { get; set; }
        public decimal penalty_amount { get; set; }
        public string isoverdue { get; set; }
    }
    // 9.4  Get Sub Agent IOU Operate List (下線管理-營運單)
    public class AgentSPIOUYLst : WsMsg {

        public List<AgentSPIOUY> data { get; set; }
        public AgentSPIOUYLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<AgentSPIOUY>();
        }
    }
    public class AgentSPIOUY {
        public long rowid { get; set; }
        public string agent_codein { get; set; }
        public string borrower_cname { get; set; }
        public decimal borrower_iou_amount { get; set; }
        public decimal pending_amount { get; set; }
        public string bet_location { get; set; }
        public string refNo { get; set; }
        public DateTime? curdatetime { get; set; }
        public int creditday { get; set; }
    }
    // 9.5  Get Sub Agent IOU Foreign List   (下線管理-海外單)
    public class AgentSPIOUFLst : WsMsg {

        public List<AgentSPIOUF> data { get; set; }
        public AgentSPIOUFLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<AgentSPIOUF>();
        }
    }
    public class AgentSPIOUF {
        public long rowid { get; set; }
        public string agent_codein { get; set; }
        public string borrower_cname { get; set; }
        public decimal borrower_iou_amount { get; set; }
        public decimal pending_amount { get; set; }
        public string siteName { get; set; }
        public string bet_location { get; set; }
        public string refno { get; set; }
        public DateTime? curdatetime { get; set; }
        public int creditday { get; set; }
        public int? dayspassed { get; set; }
    }
    // 9.6 Special IOU Record Detail Y (營運單記錄明細) 
    public class BorrowerSpecialIOURecYLst : WsMsg {

        public List<BorrowerSpecialIOURecY> data { get; set; }
        public BorrowerSpecialIOURecYLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<BorrowerSpecialIOURecY>();
        }
    }
    public class BorrowerSpecialIOURecY {
        public string borrower_cname { get; set; }
        public decimal borrower_iou_amount { get; set; }
        public decimal pending_amount { get; set; }
        public decimal penalty_amount { get; set; }
        public string company_name { get; set; }
        public DateTime? org_datetime { get; set; }
        public string bet_location { get; set; }
        public string reference_no { get; set; }
        public int credit_day { get; set; }
        public int dayspassed { get; set; }
        public string trantype { get; set; }
        public string updbyname { get; set; }
        public string remark { get; set; }
    }
    // 9.7 Special IOU Record Detail F (海外單記錄明細) 
    public class BorrowerSpecialIOURecFLst : WsMsg {

        public List<BorrowerSpecialIOURecF> data { get; set; }
        public BorrowerSpecialIOURecFLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<BorrowerSpecialIOURecF>();
        }
    }
    public class BorrowerSpecialIOURecF {
        public string borrower_cname { get; set; }
        public decimal borrower_iouamount { get; set; }
        public decimal pending_amount { get; set; }
        public decimal penalty_amount { get; set; }
        public string company_name { get; set; }
        public DateTime? org_datetime { get; set; }
        public string site_name { get; set; }
        public string reference_no { get; set; }
        public int credit_day { get; set; }
        public int dayspassed { get; set; }
        public string trantype { get; set; }
        public string updbyname { get; set; }
        public string remark { get; set; }
    }
    // 9.8 Commission from sub agent (下線收益)
    public class CompCommDrinkDtlByAgentLst : WsMsg {

        public List<CompCommDrinkDtlByAgent> data { get; set; }
        public CompCommDrinkDtlByAgentLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<CompCommDrinkDtlByAgent>();
        }
    }
    public class CompCommDrinkDtlByAgent {
        public string agent_name { get; set; }
        public string agent_code { get; set; }
        public string agent_codein { get; set; }
        public string company_no_TT { get; set; }
        public int company_no { get; set; }
        public string company_name { get; set; }
        public string currency_code_TT { get; set; }
        public string currency_code { get; set; }
        public decimal rolling_amount { get; set; }
        public decimal commission_amount { get; set; }
        public decimal drink_share { get; set; }
        public decimal drink_wynn { get; set; }
    }
    // 9.9 Agent Commission by Company (下線帳戶)
    public class AgentCommByCompLst : WsMsg {

        public List<AgentCommByComp> data { get; set; }
        public AgentCommByCompLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<AgentCommByComp>();
        }
    }
    public class AgentCommByComp {
        public int company_no { get; set; }
        public string company_cname { get; set; }
        public decimal commission_amount { get; set; }
    }

    //9.1 Get Code Dic
    public class LookUpLangLst : WsMsg {

        public List<LookUpLang> data { get; set; }
        public LookUpLangLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<LookUpLang>();
        }
    }
    public class LookUpLang {
        public string Key { get; set; }
        public string Code { get; set; }
        public string Lang { get; set; }
        public string Value { get; set; }
    }

    //10.1 Get Agent Win Loss 
    public class AgentWinLossLst : WsMsg {

        public List<DataSet_Info> DataSet_Info { get; set; }
        public List<DataSet_Credit> DataSet_Credit { get; set; }
        public List<DataSet_WinLossDtl> DataSet_WinLossDtl { get; set; }

        public AgentWinLossLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            DataSet_Info = new List<DataSet_Info>();
            DataSet_Credit = new List<DataSet_Credit>();
            DataSet_WinLossDtl = new List<DataSet_WinLossDtl>();
        }
    }

    public class DataSet_Info {
        public string wAgentCode { get; set; }
        public string wAgentCode_Old { get; set; }
        public string wCName { get; set; }
        public string wProvince { get; set; }
        public string wAgentType { get; set; }
        public string wTeamFollow { get; set; }
        public DateTime? wCreateDate { get; set; }
        public decimal wBAmount { get; set; }
        public decimal wCredit_SUM { get; set; }
        public decimal wCapitalAmt { get; set; }
        public decimal wMthInterestAmt { get; set; }
        public decimal wFreezeAmt { get; set; }
        public decimal wIOUPenalty { get; set; }
        public decimal wOutstanding_SUM { get; set; }
        public decimal wOutstanding_M { get; set; }
        public decimal wOutstanding_F { get; set; }
        public decimal wOutstanding_Y { get; set; }
        public DateTime? wBackDate { get; set; }
        public string wSolution { get; set; }
        public decimal wOutstanding_SUM_N { get; set; }
        public decimal wOutstanding_M_N { get; set; }
        public decimal wOutstanding_F_N { get; set; }
        public decimal wOutstanding_Y_N { get; set; }

        public DateTime? wBirthDate { get; set; }
        public string wPlaceOfIssue { get; set; }
        public decimal wULOutstanding_SUM { get; set; }
        public decimal wULOutstanding_M { get; set; }
        public decimal wULOutstanding_F { get; set; }
        public decimal wULOutstanding_Y { get; set; }
        public decimal wULOutstanding_SUM_N { get; set; }
        public decimal wULOutstanding_M_N { get; set; }
        public decimal wULOutstanding_F_N { get; set; }
        public decimal wULOutstanding_Y_N { get; set; }
        public string wHiddenBoss { get; set; }
        public byte[] wHiddenBossPhoto { get; set; }
    }
    public class DataSet_Credit {
        public string wCurrCode { get; set; }
        public decimal wCreditAmt { get; set; }
        public decimal wCreditCapitalAmt { get; set; }
        public decimal wCapitalAmt { get; set; }
        public decimal wForeignCapitalAmt { get; set; }
        public decimal wMthInterestAmt { get; set; }
        public decimal wMasterCasinoCreditAmt { get; set; }
        public decimal wCashLoanAmt { get; set; }
        public DateTime? wUpdDt { get; set; }
    }
    public class DataSet_WinLossDtl {
        public string wType { get; set; }
        public string wPeriod { get; set; }
        public decimal wRolling { get; set; }
        public decimal wWinloss { get; set; }
        public decimal wExpireDue { get; set; }
        public decimal wReturnM { get; set; }
        public decimal wPlaceCnt { get; set; }
        public decimal wMaxCustCapital { get; set; }


    }

    #region Get Agent Win Loss V2
    //10.1 Get Agent Win Loss 
    public class AgentWinLossLstV2 : WsMsg {

        public List<DataSet_InfoV2> DataSet_InfoV2 { get; set; }
        public List<DataSet_CreditV2> DataSet_CreditV2 { get; set; }
        public List<DataSet_WinLossDtl> DataSet_WinLossDtl { get; set; }
        public List<DataSet_CreditPreset> DataSet_CreditPreset { get; set; }
        public List<DataSet_MDLabel> DataSet_MDLabel { get; set; }
        public List<DataSet_RelationAccount> DataSet_RelatedAccount { get; set; }
        public List<DataSet_ContactCount> DataSet_ContactCount { get; set; }
        public List<DataSet_ContactDtl> DataSet_ContactDtl { get; set; }
        public string LASTCHECKIN_REMARK { get; set; }
        public List<LASTCHECKIN_DATA> LASTCHECKIN_DATA { get; set; }
        public decimal LASTCHECKIN_COMPAMOUNTINHKD { get; set; }
        public List<LASTCHECKIN_COMPDATA> LASTCHECKIN_COMPDATA { get; set; }
        public decimal? LTD_WINLOSSRATE { get; set; }

        public AgentWinLossLstV2() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            DataSet_InfoV2 = new List<DataSet_InfoV2>();
            DataSet_CreditV2 = new List<DataSet_CreditV2>();
            DataSet_WinLossDtl = new List<DataSet_WinLossDtl>();
            DataSet_CreditPreset = new List<DataSet_CreditPreset>();
            DataSet_MDLabel = new List<DataSet_MDLabel>();
        }
    }

    public class DataSet_InfoV2 {
        public string wAgentCode { get; set; }
        public string wAgentCode_Old { get; set; }
        public string wCName { get; set; }
        public string wNickName { get; set; }
        public string wProvince { get; set; }
        public string wAgentType { get; set; }
        public string wAgentIdentity { get; set; }
        public string wTeamFollow { get; set; }
        public DateTime? wCreateDate { get; set; }
        public decimal wBAmount { get; set; }
        public decimal wCredit_SUM { get; set; }
        public decimal wCapitalAmt { get; set; }
        public decimal wMthInterestAmt { get; set; }
        public decimal wFreezeAmt { get; set; }
        public decimal wIOUPenalty { get; set; }
        public decimal wOutstanding_SUM { get; set; }
        public decimal wOutstanding_M { get; set; }
        public decimal wOutstanding_F { get; set; }
        public decimal wOutstanding_Y { get; set; }
        public DateTime? wBackDate { get; set; }
        public string wSolution { get; set; }
        //public decimal wOutstanding_SUM_N { get; set; }
        //public decimal wOutstanding_M_N { get; set; }
        //public decimal wOutstanding_F_N { get; set; }
        //public decimal wOutstanding_Y_N { get; set; }

        public decimal wOutstanding_SUM_OD { get; set; }
        public decimal wOutstanding_M_OD { get; set; }
        public decimal wOutstanding_F_OD { get; set; }
        public decimal wOutstanding_Y_OD { get; set; }
        public DateTime? wBirthDate { get; set; }
        public string wPlaceOfIssue { get; set; }
        public decimal wULOutstanding_SUM { get; set; }
        public decimal wULOutstanding_M { get; set; }
        public decimal wULOutstanding_F { get; set; }
        public decimal wULOutstanding_Y { get; set; }
        //public decimal wULOutstanding_SUM_N { get; set; }
        //public decimal wULOutstanding_M_N { get; set; }
        //public decimal wULOutstanding_F_N { get; set; }
        //public decimal wULOutstanding_Y_N { get; set; }
        public string wUplvlAgentCode_Display { get; set; }
        public string wUplvlAgentCName { get; set; }
        public string wUplvlAgentNickName { get; set; }
        public string wUplvlAgentIdentity { get; set; }
        public int wUplvlAgentLevel { get; set; }
        public byte[] wAgentPhoto { get; set; }
        public decimal wULOutstanding_SUM_OD { get; set; }
        public decimal wULOutstanding_M_OD { get; set; }
        public decimal wULOutstanding_F_OD { get; set; }
        public decimal wULOutstanding_Y_OD { get; set; }
        public string wHiddenBoss { get; set; }
        public string wHiddenNickName { get; set; }
        public byte[] wHiddenBossPhoto { get; set; }
        public DateTime? wMDBossBirthDate { get; set; }
        public int? wMDBossAge { get; set; }
        public string wUplvlMDBossCName { get; set; }
        public string wUplvlMDBossNickName { get; set; }
        public string wIOUContractNo { get; set; }


    }
    public class DataSet_CreditV2 {
        public string wCurrCode { get; set; }
        public decimal? wCreditAmt { get; set; }
        public string wURemark { get; set; }
        public decimal? wCreditCapitalAmt { get; set; }
        public decimal? wCapitalAmt { get; set; }
        public decimal? wForeignCapitalAmt { get; set; }
        public decimal? wMthInterestAmt { get; set; }
        public decimal? wMasterCasinoCreditAmt { get; set; }
        public decimal? wCashLoanAmt { get; set; }
        public DateTime? wUpdDt { get; set; }
    }

    public class DataSet_CreditPreset {
        public int wRowNum { get; set; }
        public string wCurrCode { get; set; }
        public DateTime? wCreditStartDate { get; set; }
        public DateTime? wCreditEndDate { get; set; }
        public string wRemark { get; set; }
        public decimal? wCreditCaptialAmt { get; set; }

    }

    public class DataSet_MDLabel {
        public string wLabel { get; set; }
        public int? wSeq { get; set; }
        public string wColorA { get; set; }
        public string wColorB { get; set; }
        public string wTitle { get; set; }
        public string wTextColor { get; set; }


    }

    public class DataSet_RelationAccount {
        public string wAgentCode_Display { get; set; }
        public string wRelation { get; set; }
        public string wCName { get; set; }
        public string wNickName { get; set; }
        public string wMDBossCName { get; set; }
        public string wMDBossNickName { get; set; }



    }

    public class DataSet_ContactCount {
        public string wTitle { get; set; }
        public string wConactCount { get; set; }

    }


    public class DataSet_ContactDtl {
        public string wContentDate { get; set; }
        public string wType { get; set; }
        public string wContactTypeName { get; set; }
        public string wContent { get; set; }
        public string wFollowCName { get; set; }

    }

    public class LASTCHECKIN_DATA {
        public DateTime? LASTECHECKIN_DATE { get; set; }
        public string LASTCHECKIN_CURRENCY { get; set; }
        public decimal? LASTCHECKIN_CAPITAL { get; set; }
        public decimal? LASTCHECKIN_WINLOSS { get; set; }
        public int LASTCHECKIN_HASCOMP { get; set; }
    }

    public class LASTCHECKIN_COMPDATA {
        public long LASTCHECKIN_COMPROWID { get; set; }
        public string LASTCHECKIN_COMPCATEGORY { get; set; }
        public string LASTCHECKIN_COMPSUBCATEGORY { get; set; }
        public DateTime? LASTCHECKIN_COMPDATETIME { get; set; }
        public string LASTCHECKIN_COMPBY { get; set; }
        public string LASTCHECKIN_COMPCONTENT { get; set; }
        public char LASTCHECKIN_COMPRECEIVED { get; set; }
        public char LASTCHECKIN_COMPSTATUS { get; set; }
    }

    #endregion


    public class AgentDataLst : WsMsg {

        public List<DataSet_AgentDetail> DataSet_AgentDetail { get; set; }
        public List<DataSet_CreditHistory> DataSet_CreditHistory { get; set; }
        public List<DataSet_A_Detail> DataSet_A_Detail { get; set; }
        public List<DataSet_B_Detail> DataSet_B_Detail { get; set; }
        public List<DataSet_Y_Detail> DataSet_Y_Detail { get; set; }
        public List<DataSet_F_Detail> DataSet_F_Detail { get; set; }
        public List<DataSet_FSite_Detail> DataSet_FSite_Detail { get; set; }

        public AgentDataLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            DataSet_AgentDetail = new List<DataSet_AgentDetail>();
            DataSet_CreditHistory = new List<DataSet_CreditHistory>();
            DataSet_A_Detail = new List<DataSet_A_Detail>();
            DataSet_B_Detail = new List<DataSet_B_Detail>();
            DataSet_Y_Detail = new List<DataSet_Y_Detail>();
            DataSet_F_Detail = new List<DataSet_F_Detail>();
            DataSet_FSite_Detail = new List<DataSet_FSite_Detail>();
        }
    }
    public class DataSet_AgentDetail {
        public string wAgentCode_Display { get; set; }
        public DateTime? wCreateDate { get; set; }
        public string wAccountTypeInfo { get; set; }
        public string wLang1CName { get; set; }
        public string wIDTypeInfo { get; set; }
        public string wTel { get; set; }
        public string wCName { get; set; }
        public string wAgentType { get; set; }
        public string wProvince { get; set; }
        public DateTime? wBirthDate { get; set; }
        public string wIDNo { get; set; }
        public decimal wBAmount { get; set; }
        public decimal wCreditCapitalPresetAmt { get; set; }
        public decimal wTTLOutstanding_M { get; set; }
        public decimal wTTLOutstanding_F { get; set; }
        public decimal wTTLOutstanding_Y { get; set; }
        public decimal wHoldChipAmt { get; set; }
        public decimal wCapitalAmt { get; set; }
        public decimal wTTLOutstanding_OverDue { get; set; }
        public decimal wTTLOutstanding_F_OD { get; set; }
        public decimal wTTLOutstanding_Y_OD { get; set; }
        public decimal wCreditCapital { get; set; }
        public decimal wTTLIOUPenalty { get; set; }
        public decimal wTTLIOUPenalty_F { get; set; }
        public decimal wTTLIOUPenalty_Y { get; set; }
        public string wURemark { get; set; }
        public DateTime? wLastCapitalDateTime { get; set; }
        public decimal wMthInterestAmt { get; set; }
        public decimal wTTLFreezeAmt { get; set; }
        public decimal wDayPassed { get; set; }
        public decimal wDayPassed_F { get; set; }
        public decimal wDayPassed_Y { get; set; }
        public decimal wTTLOutstanding { get; set; }
        public decimal wTTLCredit_ExcludeTemp { get; set; }
        public decimal wTTL_OverDue { get; set; }
        public decimal wTTL_Penalty { get; set; }
    }
    public class DataSet_CreditHistory {
        public DateTime? wDate { get; set; }
        public string wContent { get; set; }
    }
    public class DataSet_A_Detail {
        public string wYearMth { get; set; }
        public decimal? wMaxCapital { get; set; }
        public decimal? wCheckInTimes { get; set; }
        public decimal? wCashRollS { get; set; }
        public decimal? wCashRollC { get; set; }
        public decimal? wIOURoll { get; set; }
        public decimal? wCIOURoll { get; set; }
        public decimal? wMIOURoll { get; set; }
        public decimal? wTotRollAmt { get; set; }
        public decimal? wWinLossHKD { get; set; }
        public decimal? wWinLossRatio { get; set; }
        public decimal? wCashRollRatio { get; set; }
        public decimal? wMIOURollRatio { get; set; }
        public decimal? wRtnAmtHKD { get; set; }
        public int? wOverdueCount { get; set; }
    }
    public class DataSet_B_Detail {
        public string wYearMth { get; set; }
        public decimal? wMaxCapital { get; set; }
        public decimal? wCheckInTimes { get; set; }
        public decimal? wCashRollS { get; set; }
        public decimal? wCashRollC { get; set; }
        public decimal? wIOURoll { get; set; }
        public decimal? wCIOURoll { get; set; }
        public decimal? wMIOURoll { get; set; }
        public decimal? wTotRollAmt { get; set; }
        public decimal? wWinLossHKD { get; set; }
        public decimal? wWinLossRatio { get; set; }
        public decimal? wCashRollRatio { get; set; }
        public decimal? wMIOURollRatio { get; set; }
    }
    public class DataSet_Y_Detail {
        public string wYearMth { get; set; }
        public decimal? wMaxCapital { get; set; }
        public decimal? wCheckInTimes { get; set; }
        public decimal? wCashRollS { get; set; }
        public decimal? wIOURoll { get; set; }
        public decimal? wTotRollAmt { get; set; }
        public decimal? wWinLossHKD { get; set; }
        public decimal? wWinLossRatio { get; set; }
        public decimal? wCashRollRatio { get; set; }
        public decimal? wMIOURollRatio { get; set; }

    }
    public class DataSet_F_Detail {
        public string wYearMth { get; set; }
        public decimal? wMaxCapital { get; set; }
        public decimal? wCheckInTimes { get; set; }
        public decimal? wCashRollS { get; set; }
        public decimal? wCashRollC { get; set; }
        public decimal? wIOURoll { get; set; }
        public decimal? wCIOURoll { get; set; }
        public decimal? wMIOURoll { get; set; }
        public decimal? wTotRollAmt { get; set; }
        public decimal? wWinLossHKD { get; set; }
        public decimal? wWinLossRatio { get; set; }
        public decimal? wCashRollRatio { get; set; }
        public decimal? wMIOURollRatio { get; set; }
    }
    public class DataSet_FSite_Detail {
        public string wYearMth { get; set; }
        public decimal? wMaxCapital { get; set; }
        public decimal? wCheckInTimes { get; set; }
        public string wGameSite { get; set; }
        public decimal? wTotRollAmt { get; set; }
        public decimal? wWinLossHKD { get; set; }
        public decimal? wWinLossRatio { get; set; }
    }

    public class ActionVerifyRtn : IVRMsg {
        public ActionVerifyRtn() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
        }
    }




    //10.1 Get Agent Win Loss 
    public class AgentWinLossLstV3 : WsMsg {

        public byte[] wImage { get; set; }


        public AgentWinLossLstV3() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            wImage = new byte[0];

        }
    }

    public class BlackListListData {
        public long RefRID { get; set; }

        public string BlackListName { get; set; }

        public string BlackListTransliterate { get; set; }

        public string Nationality { get; set; }


        public DateTime? BirthDate { get; set; }

        public string IDTypeName { get; set; }

        public string IDNo { get; set; }

        public string ProhibitEndDate { get; set; }

        public char? RecordState { get; set; }

        public string RecStatus { get; set; }

        public string Remark { get; set; }

        public string ImageData { get; set; }
    }

    public class SUN_GetAgent_ExistRp : WsMsg {
        public string AgentCodeIn { get; set; }
        public string IsAgentExist { get; set; }
        public string IsStoreCard { get; set; }
    }
}
