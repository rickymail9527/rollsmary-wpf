using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetSettleItemSet_SpecialRt : BaseListRt {

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pChipCode { get; set; }

        [DataMember]
        public string pPlayType { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public DateTime? pUpdDt { get; set; }

        [DataMember]
        public long? pSpecificCommissionApplicationRID { get; set; }
    }
}
