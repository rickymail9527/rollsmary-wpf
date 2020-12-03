using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetSettleItemSetRt : BaseListRt {

        [DataMember]
        public List<GetSettleItemSetResult> pData { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public long? pSpecificCommissionApplicationRID { get; set; }
    }
}