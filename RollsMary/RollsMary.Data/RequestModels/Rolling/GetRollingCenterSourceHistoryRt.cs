using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    public class GetRollingCenterSourceHistoryRt : BaseListRt {
        [DataMember]
        public string pBatchGuid { get; set; }

        [DataMember]
        public char pWithCheckout { get; set; }


    }
}
