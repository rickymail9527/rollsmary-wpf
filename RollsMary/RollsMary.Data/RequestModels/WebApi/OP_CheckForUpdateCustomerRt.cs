using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OP_CheckForUpdateCustomerRt : BaseRt {
        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public string pGroup { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public DateTime? pUpdDt { get; set; }
    }
}
