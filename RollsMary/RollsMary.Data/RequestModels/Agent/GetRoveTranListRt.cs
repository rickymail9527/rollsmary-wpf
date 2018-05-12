using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetRoveTranListRt : BaseListRt {

        //pAgentCodeIn,pDateFrom, pDateTo, ,pCompNo, pCustName
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pDateFrom { get; set; }

        [DataMember]
        public DateTime? pDateTo { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCustName { get; set; }
    }
}