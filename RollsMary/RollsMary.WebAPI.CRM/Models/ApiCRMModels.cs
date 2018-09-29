using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;
using RollsMary.Share.Helper;

namespace RollsMary.WebAPI.CRM.Models {

    // AccountOverview2015
    public class CRM_AgentSummaryLst : WsMsg {

        public List<CRM_AgentSummary> data { get; set; }
        public CRM_AgentSummaryLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<CRM_AgentSummary>();
        }
    }

    public class CRM_AgentSummary {
        public string AgentId { get; set; }
        public string Currency { get; set; }
        public decimal CurrentChipTranB { get; set; }
        public decimal CurrentFreezeCredit { get; set; }
        public decimal CurrentChipTranI { get; set; }
        public decimal CurrentMarker { get; set; }
        public decimal ExpenseThisMonth { get; set; }
        public decimal ExpenseLastMonth { get; set; }
        public decimal ExpensePast2Month { get; set; }
        public decimal RollingThisMonth { get; set; }
        public decimal RollingLastMonth { get; set; }
        public decimal RollingPast2Month { get; set; }
    }

    // AccountPointBal2015
    public class CRM_AgentExpDrinkLst : WsMsg {

        public List<CRM_AgentExpDrink> data { get; set; }
        public CRM_AgentExpDrinkLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<CRM_AgentExpDrink>();
        }
    }

    public class CRM_AgentExpDrink {
        public Int64 AgentId { get; set; }
        public string Currency { get; set; }
        public decimal PointsCommon { get; set; }
        public decimal PointsWynn { get; set; }
        public decimal PointsBonus { get; set; }
    }

    // Account&Contact2015
    public class CRM_AgentInfo : WsMsg {

        public string AgentId { get; set; }
        public string AgentCode { get; set; }
        public string AgentCodeOld { get; set; }
        public string AgentCode_Src { get; set; }
        public string ParentAgentId { get; set; }
        public string IsShareholder { get; set; }
        public string AgentName { get; set; }
        public string AccountType { get; set; }
        public string AgentType { get; set; }
        public string LevelType { get; set; }
        public string Type { get; set; }
        public DateTime CreatedOn { get; set; }
        public DateTime? LastUpdated { get; set; }
        public int CompanyNo { get; set; }
        public string Status { get; set; }
        public int AgentLevel { get; set; }
        public char ExpenseAutoTransfer { get; set; }
        public string CardType { get; set; }
        public string CardNo { get; set; }
        public DateTime? CardExpiryDate { get; set; }
        public string Nationality { get; set; }
        public string Province { get; set; }
        public DateTime? BirthDate { get; set; }
        public string Address { get; set; }

        public List<CRM_AgentRemarkHis> desc { get; set; }
        public List<CRM_AgentInfo_Auth> contact { get; set; }
        public List<CRM_UsrSMSTel> smstel { get; set; }
        public CRM_AgentInfo() {
            this.Reset();
        }     
        public override void Reset() {
            base.Reset();
            desc = new List<CRM_AgentRemarkHis>();
            contact = new List<CRM_AgentInfo_Auth>();
        }
    }

    public class CRM_AgentRemarkHis {
        public Int64 DescId { get; set; }
        public string DescDetail { get; set; }
        public DateTime DescCreatedOn { get; set; }
        public string DescOwner { get; set; }
        public string DescStatus { get; set; }
    }

    public class CRM_AgentInfo_Auth {
        public Int64 ContactId { get; set; }
        public string AuthIdentity { get; set; }
        public string eName { get; set; }
        public string cName { get; set; }
        public string Nickname { get; set; }
        public string Phone { get; set; }
        public string SMS { get; set; }
        public string RollingPhone { get; set; }
        public string IdType { get; set; }
        public string IdNo { get; set; }
        public DateTime? IdExpiryDate { get; set; }
        public string SpokenLang { get; set; }
        public string WrittenLang { get; set; }
        public char Sex { get; set; }
        public DateTime? DateOfBirth { get; set; }
        public char AuComm { get; set; }
        public char AuShopping { get; set; }
        public char AuIOU { get; set; }
        public char AuRoom { get; set; }
        public char AuTicket { get; set; }
        public char AuExp { get; set; }
        public char AuStore { get; set; }
        public char AuOther { get; set; }
        public string AuOtherRemark { get; set; }
        public char ContactStatus { get; set; }
    }

    public class CRM_UsrSMSTel {        
        public string SMSGrp { get; set; }
        public string DialCode { get; set; }
        public string Tel { get; set; }
    }

    // SyncExpense2015
    public class CRM_ExpenSync : WsMsg {

        public string AcsId { get; set; }
        public CRM_ExpenSync() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }
    }

    // Get AgentBalRollingMth
    public class CRM_AgentBalRollingMthLst : WsMsg {
        public List<CRM_AgentBalRollingMth> data { get; set; }
        public CRM_AgentBalRollingMthLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<CRM_AgentBalRollingMth>();
        }
    }

    public class CRM_AgentBalRollingMth {
        public string YearMth { get; set; }
        public string AgentCodeIn { get; set; }
        public int CompNo { get; set; }
        public string CurrCode { get; set; }
        public decimal Rolling { get; set; }
        public decimal RollingHKD { get; set; }
        public decimal RollingKey { get; set; }
        public decimal RollingKeyHKD { get; set; }
        public decimal RollingClosed { get; set; }
        public decimal RollingClosedHKD { get; set; }
        public decimal RollingInstantSettled { get; set; }
        public decimal RollingInstantSettledHKD { get; set; }
        public decimal RollingBPlay { get; set; }
        public decimal RollingBPlayHKD { get; set; }     
    }
    /*---------------------------*/

    //[DataContract]
    //public class CRM_AgentRt
    //{
    //    [DataMember]
    //    public string AgentId { get; set; }
    //    [DataMember]
    //    public string AgentCode { get; set; }
    //}

    //[DataContract]
    //public class CRM_GetExpDrinkRt
    //{
    //    [DataMember]
    //    public string AgentId { get; set; }
    //    [DataMember]
    //    public string YearMth { get; set; }
    //    [DataMember]
    //    public string Location { get; set; }

    //    public CRM_GetExpDrinkRt()
    //    {
    //        this.YearMth = "";
    //        this.Location = "macau";
    //    }
    //}

    //[DataContract]
    //public class CRM_SetExpRt
    //{
    //    [DataMember]
    //    public long AcsId { get; set; }
    //    [DataMember]
    //    public string RefSysId { get; set; }
    //    [DataMember]
    //    public int CompNo { get; set; }
    //    [DataMember]
    //    public string AgentId { get; set; }
    //    [DataMember]
    //    public string CustName { get; set; }
    //    [DataMember]
    //    public DateTime ExpDatetime { get; set; }
    //    [DataMember]
    //    public DateTime InvoiceDatetime { get; set; }
    //    [DataMember]
    //    public string Type { get; set; }
    //    [DataMember]
    //    public string RoomNo { get; set; }
    //    [DataMember]
    //    public int Unit { get; set; }
    //    [DataMember]
    //    public decimal UnitPrice { get; set; }
    //    [DataMember]
    //    public string ExpDesc { get; set; }
    //    [DataMember]
    //    public decimal RefAmount { get; set; }
    //    [DataMember]
    //    public decimal ExpAmount { get; set; }
    //    [DataMember]
    //    public string ReferenceNo { get; set; }
    //    [DataMember]
    //    public string CardNo { get; set; }
    //    [DataMember]
    //    public string ExtUpdBy { get; set; }
    //    [DataMember]
    //    public string Remark { get; set; }
    //    [DataMember]
    //    public string AuthorizerName { get; set; }
    //    [DataMember]
    //    public string expCategory { get; set; }
    //}

    //[DataContract]
    //public class CRM_GetAgentBalRollingMthRt
    //{
    //    [DataMember]
    //    public DateTime? StartDateTime { get; set; }
    //    [DataMember]
    //    public DateTime? EndDateTime { get; set; }
    //}

    //[DataContract]
    //public class GetCRMAgentCodeInRt : BaseListRt
    //{

    //    [DataMember]
    //    public string pAgentCodeIn { get; set; }
    //}

  

}