using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class SetForeignTourRt : BaseRt {

        [DataMember]
        public string pTourNo { get; set; }

        [DataMember]
        public string pTourType { get; set; }

        [DataMember]
        public string pGameSite { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime pStartDate { get; set; }

        [DataMember]
        public string pTourRemark { get; set; }

        [DataMember]
        public string pXMLCustomerInfo { get; set; }
    }
}