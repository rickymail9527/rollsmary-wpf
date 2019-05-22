using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class GetIOUByRollTranNo_PLACERt : BaseListRt {
        [DataMember]
        public string pRollTranNo { get; set; }
    }
}
