using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetAgentCredit_ByFilterRt : BaseListRt {

        [DataMember]
        public long? RowID { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pDateFrom { get; set; }

        [DataMember]
        public DateTime? pDateTo { get; set; }

        [DataMember]
        public string pStatus { get; set; }
    }
}