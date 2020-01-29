using RollsMary.Share.Helper;
using System.Collections.Generic;

namespace RollsMary.WebAPI.LIMO.Models {

    // 2.1	Get Agent Summary
    public class LIMO_AgentInfo : WsMsg {

        public string agent_rid { get; set; }
        public string agent_name { get; set; }
        public string agent_tel { get; set; }
        public string agent_type { get; set; }
        //public string agent_tiers { get; set; }
        public LIMO_AgentInfo() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
        }
    }

    // SyncExpense
    public class LIMO_ExpenSync : WsMsg {

        public string AcsId { get; set; }
        public LIMO_ExpenSync() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }
    }

    public class LIMO_CustomerProfileList : WsMsg {
        public List<LIMO_CustomerProfile> Data { get; set; }

        public LIMO_CustomerProfileList() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
        }

        public class LIMO_CustomerProfile {
            public string AgentId { get; set; }
            public string AgentName { get; set; }
            public string AgentCode { get; set; }
            public string AgentCodeOld { get; set; }
            public string AgentCodeSrc { get; set; }
            public string LineGrp { get; set; }
            public string Sex { get; set; }
            public string IsShareholder { get; set; }
            public int AgentLevel { get; set; }
            public string MarketLevelType { get; set; }
            public string StopExp { get; set; }
            public string PhoneNo { get; set; }
            public string Status { get; set; }
            public string UpdDatetime { get; set; }
            public string AccountType { get; set; }
            public string IsNewAccount { get; set; }
            public string AuthType { get; set; }
            public string UpLvlAgentId { get; set; }
            public string CreateDate { get; set; }
            public string IsMarketingClient { get; set; }
            public string Country { get; set; }
            public long? Province { get; set; }
            public long? City { get; set; }
            public long? County { get; set; }
            public long? Street { get; set; }
            public string IsPatron { get; set; }
            public string HiddenBossName { get; set; }
            public string wAuthIdentity { get; set; }
            public string AgentType { get; set; }
            public string MthendName { get; set; }
            public string MthendSubname { get; set; }
            public string MthendCode { get; set; }
            public char? Arrears100Days { get; set; }
            public string MembershipDueDateTime { get; set; }
            public string MembershipLevelDueDateTime { get; set; }
            public char? BigPlayer1000 { get; set; }
            public char? BigPlayer3000 { get; set; }
            public char? BigPlayer5000 { get; set; }
            public string AccountTypeName { get; set; }
            public string AccountTypeSubName { get; set; }
            public char? IsAuthFreeCar { get; set; }
            public char? IsAuthChargedCar { get; set; }
            public char? DeFreezeGift { get; set; }
            public char? DeFreezeService { get; set; }
            public char? FreezeGift { get; set; }
            public char? FreezeService { get; set; }
            public List<RemarkHistory> RemarkHistoryList { get; set; }

            public class RemarkHistory {
                public long? DescId { get; set; }
                public string DescDetail { get; set; }
                public string DescCreatedOn { get; set; }
                public string DescOwner { get; set; }
                public string DescStatus { get; set; }
                public string Location { get; set; }
                public string ExpireDatetime { get; set; }
            }

            public List<TelModel> TelList { get; set; }

            public class TelModel {
                public string wAgentCodeIn { get; set; }
                public string wDialCode { get; set; }
                public string wTel { get; set; }
                public string wSMSGrp { get; set; }
                public int wSeq { get; set; }
            }
        }
    }

    public class LIMO_CustomerProfileByAgentCodeInList : WsMsg {
        public List<LIMO_CustomerByAgentCodeInProfile> Data { get; set; }

        public LIMO_CustomerProfileByAgentCodeInList() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
        }

        public class LIMO_CustomerByAgentCodeInProfile {
            public string AgentId { get; set; }
            public string AgentName { get; set; }
            public string AgentCode { get; set; }
            public string AgentCodeOld { get; set; }
            public string AgentCodeSrc { get; set; }
            public string LineGrp { get; set; }
            public string Sex { get; set; }
            public string IsShareholder { get; set; }
            public int AgentLevel { get; set; }
            public string MarketLevelType { get; set; }
            public string StopExp { get; set; }
            public string PhoneNo { get; set; }
            public string Status { get; set; }
            public string UpdDatetime { get; set; }
            public string AccountType { get; set; }
            public string AgentTeirs { get; set; }
            public string IsNewAccount { get; set; }
            public string AuthType { get; set; }
            public string UpLvlAgentId { get; set; }
            public string CreateDate { get; set; }
            public string IsMarketingClient { get; set; }
            public string Country { get; set; }
            public long? Province { get; set; }
            public long? City { get; set; }
            public long? County { get; set; }
            public long? Street { get; set; }
            public string IsPatron { get; set; }
            public string HiddenBossName { get; set; }
            public string wAuthIdentity { get; set; }
            public string AgentType { get; set; }
            public string MthendName { get; set; }
            public string MthendSubname { get; set; }
            public string MthendCode { get; set; }
            public char? Arrears100Days { get; set; }
            public string MembershipDueDateTime { get; set; }
            public string MembershipLevelDueDateTime { get; set; }
            public char? BigPlayer1000 { get; set; }
            public char? BigPlayer3000 { get; set; }
            public char? BigPlayer5000 { get; set; }
            public string AccountTypeName { get; set; }
            public string AccountTypeSubName { get; set; }
            public char? IsAuthFreeCar { get; set; }
            public char? IsAuthChargedCar { get; set; }
            public char? DeFreezeGift { get; set; }
            public char? DeFreezeService { get; set; }
            public char? FreezeGift { get; set; }
            public char? FreezeService { get; set; }
            public List<RemarkHistory> RemarkHistoryList { get; set; }

            public class RemarkHistory {
                public long? DescId { get; set; }
                public string DescDetail { get; set; }
                public string DescCreatedOn { get; set; }
                public string DescOwner { get; set; }
                public string DescStatus { get; set; }
                public string Location { get; set; }
                public string ExpireDatetime { get; set; }
            }

            public List<TelModel> TelList { get; set; }

            public class TelModel {
                public string wAgentCodeIn { get; set; }
                public string wDialCode { get; set; }
                public string wTel { get; set; }
                public string wSMSGrp { get; set; }
                public int wSeq { get; set; }
            }
        }
    }

    public class LIMO_CustomerDailyRollingList : WsMsg {
        public List<LIMO_CustomerDailyRolling> Data { get; set; }

        public LIMO_CustomerDailyRollingList() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
        }

        public class LIMO_CustomerDailyRolling {
            public string AgentId { get; set; }
            public string Period { get; set; }
            public int RollHeadCount_Current { get; set; }
            public int RollHeadCount_LastMth { get; set; }
            public decimal LocalRollingMth { get; set; }
            public decimal ForeignRollingMth { get; set; }
            public List<Rolling> RollList { get; set; }

            public class Rolling {
                public string Date { get; set; }
                public int RollHeadCount { get; set; }
                public decimal LocalRolling { get; set; }
                public decimal ForeignRolling { get; set; }
                public string UpdDatetime { get; set; }
            }
        }
    }

    public class LIMO_GetPointCommInfoList : WsMsg {
        public List<LIMO_PointCommInfo> Data { get; set; }

        public LIMO_GetPointCommInfoList() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
        }

        public class LIMO_PointCommInfo {
            public string Type { get; set; }
            public string CurrCode { get; set; }
            public decimal Amount_Share { get; set; }
            public decimal Amount_NonShare { get; set; }
        }
    }

    public class LIMO_ExpTranUpdate : WsMsg {

        public string AcsId { get; set; }
        public LIMO_ExpTranUpdate() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }
    }

    // 2.1	Get LimoOrder max updDt
    public class LIMO_GetLimoOrderMaxUpdDt : WsMsg {

        public string maxUpdDt { get; set; }
        public LIMO_GetLimoOrderMaxUpdDt() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
        }
    }

    // 1.7	GetCustomerIdentity
    public class LIMO_GetCustomerIdentityList : WsMsg {

        public List<LIMO_GetCustomerIdentity> Data { get; set; }


        public LIMO_GetCustomerIdentityList() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
        }

        public class LIMO_GetCustomerIdentity {
            public long RowID { get; set; }

            public string AgentId { get; set; }

            public long DeptRid { get; set; }

            public string Type { get; set; }

            public string Value { get; set; }

            public string CurDateTime { get; set; }

            public long UpdBy { get; set; }

            public string UpdDt { get; set; }

            public string Remark { get; set; }
        }
    }

    public class LIMO_GetServiceCounterList : WsMsg {
        public List<LIMO_GetServiceCounter> Data { get; set; }

        public LIMO_GetServiceCounterList() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }

        public class LIMO_GetServiceCounter {
            public string CounterCd { get; set; }
            public string CounterName { get; set; }
            public int SeqNo { get; set; }
            public string DateCreated { get; set; }
            public long CreatedBy { get; set; }
            public string DateUpdated { get; set; }
            public long UpdatedBy { get; set; }
            public int State { get; set; }
            public int CompNo { get; set; }
            public int SmsRoomId { get; set; }
        }

    }

    public class LIMO_GetProgramCentreAgentList : WsMsg {
        public List<LIMO_GetProgramCentreAgent> Data { get; set; }

        public LIMO_GetProgramCentreAgentList() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }

        public class LIMO_GetProgramCentreAgent {
            public long RowID { get; set; }
            public string RefNo { get; set; }
            public string ProgramName { get; set; }
            public char RecStatus { get; set; }
        }

    }



}