using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {
    [DataContract]
    public class GetChip_ByCompNoRt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }
    }
}
