using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetIOUBonusWorkListDtlRt : BaseListRt {

        [DataMember]
        public string pRollTranNo { get; set; }
    }
}