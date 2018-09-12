using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetSettleInstant_ChipTranGuidRt : BaseListRt {

        [DataMember]
        public string pSettleTranNo { get; set; }
    }
}