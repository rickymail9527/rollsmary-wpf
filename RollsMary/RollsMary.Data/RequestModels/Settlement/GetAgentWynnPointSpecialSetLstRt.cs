using System;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Settlement {
    [DataContract]
    public class GetAgentWynnPointSpecialSetLstRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pRecStatus { get; set; }

        [DataMember]
        public DateTime? pFDate { get; set; }

        [DataMember]
        public DateTime? pTDate { get; set; }

        [DataMember]
        public int pPageSize { get; set; }

        [DataMember]
        public int pPageNum { get; set; }
    }
}
