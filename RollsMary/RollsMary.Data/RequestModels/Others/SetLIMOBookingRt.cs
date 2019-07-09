using RollsMary.Data.DataContext.OthersContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;
using System;
namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class SetLIMOBookingRt : BaseRt {

        [DataMember]
        public long pRequestId;

        [DataMember]
        public string pDomainCd;

        [DataMember]
        public string pAgentId;

        [DataMember]
        public string pAgentName;

        [DataMember]
        public string pCustId;

        [DataMember]
        public string pCustName;

        [DataMember]
        public int? pDist;

        [DataMember]
        public string pPhone;

        [DataMember]
        public DateTime pServiceDate;

        [DataMember]
        public string pRoutes;

        [DataMember]
        public string pRemarks;

        [DataMember]
        public string pRequestStaffName;

        [DataMember]
        public string pRequestStaffDept;

        [DataMember]
        public int? pRequestStaffDist;

        [DataMember]
        public string pRequestStaffPhone;
    }

    public class SetLIMOBookingAPIRt {

        public long requestId { get; set; }

        public string domainCd { get; set; }

        public long agentId { get; set; }

        public string agentName { get; set; }

        public long? custId { get; set; }

        public string custName { get; set; }

        public string dist { get; set; }
    
        public string phone { get; set; }

        public string serviceDate { get; set; }

        public string routes { get; set; }

        public string remarks { get; set; }

        public string requestStaffName { get; set; }

        public string requestStaffDept { get; set; }

        public string requestStaffDist { get; set; }

        public string requestStaffPhone { get; set; }
    }
}