using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    public class GetVIPRollTranRt : BaseListRt {
        [DataMember]
        public string pAgendCodeIn { get; set; }

        [DataMember]
        public DateTime? pInDateTime { get; set; }

        [DataMember]
        public int pPageNum { get; set; }
        [DataMember]
        public int pPageSize { get; set; }
    }



}
