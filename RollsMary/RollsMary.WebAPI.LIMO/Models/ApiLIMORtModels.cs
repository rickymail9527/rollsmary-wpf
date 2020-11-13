using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.LIMO.Models {
    public class ApiLIMORtModels {
    }


    [DataContract]
    public class LIMO_SetExpRt {
        [DataMember]
        public long AcsId { get; set; }
        [DataMember]
        public string LimoSysId { get; set; }
        [DataMember]
        public int CompNo { get; set; }
        [DataMember]
        public string AgentId { get; set; }
        [DataMember]
        public string CustName { get; set; }
        [DataMember]
        public DateTime ExpDatetime { get; set; }
        [DataMember]
        public DateTime InvoiceDatetime { get; set; }
        //[DataMember]
        //public string Type { get; set; }
        //[DataMember]
        //public string RoomNo { get; set; }     
        //[DataMember]
        //public int Unit { get; set; }
        //[DataMember]
        //public decimal UnitPrice { get; set; }
        [DataMember]
        public string PaymentMethod { get; set; }
        [DataMember]
        public string Currency { get; set; }
        [DataMember]
        public decimal RefAmount { get; set; }
        [DataMember]
        public decimal ExpAmount { get; set; }
        [DataMember]
        public string ReferenceNo { get; set; }
        [DataMember]
        public string CardNo { get; set; }
        [DataMember]
        public string ExtUpdBy { get; set; }
        [DataMember]
        public string Remark { get; set; }
        [DataMember]
        public string AuthorizerName { get; set; }
        [DataMember]
        public long ProgramCentreRID { get; set; }
    }


    [DataContract]
    public class LIMO_GetAgentRt {
        [DataMember]
        public string agent_code { get; set; }
    }

    [DataContract]
    public class LIMO_GetCustomerProfileRt {
        [DataMember]
        public DateTime? FromDatetime { get; set; }
        [DataMember]
        public DateTime? ToDatetime { get; set; }
    }


    [DataContract]
    public class LIMO_GetCustomerProfileByAgentCodeInRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string agent_code { get; set; }
    }

    [DataContract]
    public class LIMO_GetCustomerDailyRollingRt {
        [DataMember]
        public string AgentId { get; set; }
        [DataMember]
        public DateTime? StartDatetime { get; set; }
    }

    [DataContract]
    public class LIMO_GetPointCommInfoRt {
        [DataMember]
        public string AgentCodeIn { get; set; }
    }

    [DataContract]
    public class LIMO_SetExpTranUpdateRt {
        [DataMember]
        public long AcsId { get; set; }
        [DataMember]
        public string LimoSysId { get; set; }
        [DataMember]
        public int CompNo { get; set; }
        [DataMember]
        public string Remark { get; set; }
        [DataMember]
        public string ReferenceNo { get; set; }
    }

    [DataContract]
    public class LIMO_ExpTranUpdateModel {
        [DataMember]
        public string wRemark { get; set; }
        [DataMember]
        public string wVoucherNo { get; set; }
    }

    public class LIMO_SetProcessLimoOrderRt {
        [DataMember]
        public List<LIMO_SetProcessLimoOrderModel> wLimoOrderLst { get; set; }

    }

    [DataContract]
    public class LIMO_SetProcessLimoOrderModel : LIMO_SetProcessLimoOrderBaseModel {
        [DataMember]
        public List<LIMO_SetProcessLimoOrderDtlModel> wLimoOrderDtlLst { get; set; }
    }

    [DataContract]
    public class LIMO_SetProcessLimoOrderDtlModel {
        [DataMember]
        public long RowID { get; set; }
        [DataMember]
        public long wLimoOrderRid { get; set; }
        [DataMember]
        public long wOrderID { get; set; }
        [DataMember]
        public string wCheckpointTitle { get; set; }
        [DataMember]
        public int wArrivedSeqNo { get; set; }
        [DataMember]
        public DateTime wCreateDateTime { get; set; }
        [DataMember]
        public DateTime wUpdDt { get; set; }
        [DataMember]
        public long wUpdBy { get; set; }
    }


    [DataContract]
    public class LIMO_SetProcessLimoOrderBaseModel {
        [DataMember]
        public long RowID { get; set; }
        [DataMember]
        public long wOrderID { get; set; }
        [DataMember]
        public string wAgentCodeIn { get; set; }
        [DataMember]
        public DateTime wServiceTime { get; set; }
        [DataMember]
        public DateTime? wStartDate { get; set; }
        [DataMember]
        public DateTime? wEndDate { get; set; }
        [DataMember]
        public string wPlateNo { get; set; }
        [DataMember]
        public string wDomainCd { get; set; }
        [DataMember]
        public string wPassengerLst { get; set; }
        [DataMember]
        public int wNumPassengers { get; set; }
        [DataMember]
        public string wStatus { get; set; }
        [DataMember]
        public DateTime wCreateDateTime { get; set; }
        [DataMember]
        public DateTime wUpdDt { get; set; }
        [DataMember]
        public long wUpdBy { get; set; }
        [DataMember]
        public int wTripNo { get; set; }
        [DataMember]
        public int wManualTripNo { get; set; }

        [DataMember]
        public string wRecordState { get; set; }

        [DataMember]
        public int? wMainCompNo { get; set; }
    }

    [DataContract]
    public class LIMO_GetCustomerProfile_TelRt {
        [DataMember]
        public List<LIMO_GetCustomerProfile_Tel_Agent> pAgentList { get; set; }

    }

    public class LIMO_GetCustomerProfile_Tel_Agent {
        public string wAgentCodeIn { get; set; }
    }

    [DataContract]
    public class LIMO_GetCustomerIdentityRt {
        [DataMember]
        public DateTime? LstUpdDt { get; set; }

    }

    [DataContract]
    public class LIMO_GetServiceCounterRt {
        [DataMember]
        public DateTime? LstUpdDt { get; set; }
    }

    [DataContract]
    public class LIMO_GetProgramCentreAgentRt {
        [DataMember]
        public string AgentCodeIn { get; set; }
    }

}